# Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu closures cannot change outer variables, so the interpreter passes its state (globals and output) along:
# interp returns {v, st} and the parser returns {node, i}. Variable names and string values are kept in the nodes.

# Turn the escapes \n and \\ of a quoted string literal into characters
def unescape [lit: string] {
    let s = ($lit | str substring 1..<(($lit | str length) - 1))
    let n = ($s | str length)
    mut out = ""
    mut i = 0
    while $i < $n {
        let c = ($s | str substring $i..<($i + 1))
        let d = (if ($i + 1) < $n { $s | str substring ($i + 1)..<($i + 2) } else { "" })
        if $c == "\\" and $d == "n" {
            $out = $out + "\n"
            $i = $i + 1
        } else if $c == "\\" and $d == "\\" {
            $out = $out + "\\"
            $i = $i + 1
        } else {
            $out = $out + $c
        }
        $i = $i + 1
    }
    $out
}

def load-ast [lines: list<string>, i: int] {
    if $i >= ($lines | length) {
        return {node: null, i: $i}
    }
    let s = ($lines | get $i | str trim --right)
    let tok = ($s | split row " " | first)
    if ($tok | str starts-with ";") {
        return {node: null, i: ($i + 1)}
    }
    # if there is extra data, get it
    let p = ($s | str substring ($tok | str length).. | str trim)
    if ($p | str length) > 0 {
        let v = (match $tok {
            "Integer" => ($p | into int),
            "String" => (unescape $p),
            _ => $p,
        })
        return {node: {t: $tok, l: null, r: null, v: $v}, i: ($i + 1)}
    }
    let left = (load-ast $lines ($i + 1))
    let right = (load-ast $lines $left.i)
    {node: {t: $tok, l: $left.node, r: $right.node, v: 0}, i: $right.i}
}

# C division and remainder truncate toward zero
def cdiv [a: int, b: int] {
    let q = (($a | math abs) // ($b | math abs))
    if ($a < 0) != ($b < 0) { 0 - $q } else { $q }
}

def b2i [b: bool] {
    if $b { 1 } else { 0 }
}

# interpret the parse tree: returns {v, st}, st is {g: globals, out: output text}
def interp [x, st: record] {
    if $x == null {
        return {v: 0, st: $st}
    }
    match $x.t {
        "Integer" => { {v: $x.v, st: $st} },
        "Identifier" => { {v: ($st.g | get -o $x.v | default 0), st: $st} },
        "Assign" => {
            let r = (interp $x.r $st)
            {v: $r.v, st: {g: ($r.st.g | upsert $x.l.v $r.v), out: $r.st.out}}
        },
        "Negate" => {
            let a = (interp $x.l $st)
            {v: (0 - $a.v), st: $a.st}
        },
        "Not" => {
            let a = (interp $x.l $st)
            {v: (b2i ($a.v == 0)), st: $a.st}
        },
        "And" => {
            let a = (interp $x.l $st)
            if $a.v == 0 {
                {v: 0, st: $a.st}
            } else {
                let b = (interp $x.r $a.st)
                {v: (b2i ($b.v != 0)), st: $b.st}
            }
        },
        "Or" => {
            let a = (interp $x.l $st)
            if $a.v != 0 {
                {v: 1, st: $a.st}
            } else {
                let b = (interp $x.r $a.st)
                {v: (b2i ($b.v != 0)), st: $b.st}
            }
        },
        "If" => {
            let c = (interp $x.l $st)
            let r = if $c.v != 0 { interp $x.r.l $c.st } else { interp $x.r.r $c.st }
            {v: 0, st: $r.st}
        },
        "While" => {
            mut e = $st
            loop {
                let c = (interp $x.l $e)
                $e = $c.st
                if $c.v == 0 { break }
                $e = (interp $x.r $e).st
            }
            {v: 0, st: $e}
        },
        "Prtc" => {
            let a = (interp $x.l $st)
            {v: 0, st: {g: $a.st.g, out: ($a.st.out + (char -i $a.v))}}
        },
        "Prti" => {
            let a = (interp $x.l $st)
            {v: 0, st: {g: $a.st.g, out: ($a.st.out + ($a.v | into string))}}
        },
        "Prts" => {
            # the argument is a String leaf
            {v: 0, st: {g: $st.g, out: ($st.out + $x.l.v)}}
        },
        "Sequence" => {
            let a = (interp $x.l $st)
            let b = (interp $x.r $a.st)
            {v: 0, st: $b.st}
        },
        _ => {
            let a = (interp $x.l $st)
            let b = (interp $x.r $a.st)
            let v = (match $x.t {
                "Add" => ($a.v + $b.v),
                "Subtract" => ($a.v - $b.v),
                "Multiply" => ($a.v * $b.v),
                "Divide" => (cdiv $a.v $b.v),
                "Mod" => ($a.v - $b.v * (cdiv $a.v $b.v)),
                "Less" => (b2i ($a.v < $b.v)),
                "Greater" => (b2i ($a.v > $b.v)),
                "LessEqual" => (b2i ($a.v <= $b.v)),
                "GreaterEqual" => (b2i ($a.v >= $b.v)),
                "Equal" => (b2i ($a.v == $b.v)),
                "NotEqual" => (b2i ($a.v != $b.v)),
                _ => { error make {msg: $"interp: unknown tree type ($x.t)"} },
            })
            {v: $v, st: $b.st}
        },
    }
}

def main [file?: string] {
    let fn = ($file | default "rsc/input.txt")
    let lines = (open --raw $fn | lines)
    let ast = (load-ast $lines 0)
    let r = (interp $ast.node {g: {}, out: ""})
    print -n $r.st.out
}
