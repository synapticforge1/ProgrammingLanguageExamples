# Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
# Transliterated from main_py.py (Rosetta Code has no Nu solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no built-in eval for a string (source needs a parse-time constant), so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
def char-at [chars: list<string>, i: int] {
    if $i < ($chars | length) { $chars | get $i } else { "" }
}

def skip-ws [chars: list<string>, pos: int] {
    mut p = $pos
    while (char-at $chars $p) == " " { $p += 1 }
    $p
}

# One recursive command: kind "unary" or "expr"; returns {v, pos}.
def ev [kind: string, chars: list<string>, pos: int, a: int, b: int] {
    if $kind == "unary" {
        let p = (skip-ws $chars $pos)
        let c = (char-at $chars $p)
        if $c == "-" {
            let r = (ev "unary" $chars ($p + 1) $a $b)
            {v: (0 - $r.v), pos: $r.pos}
        } else if ($c =~ '^[0-9]$') {
            mut q = $p
            mut v = 0
            while ((char-at $chars $q) =~ '^[0-9]$') {
                $v = $v * 10 + ((char-at $chars $q) | into int)
                $q += 1
            }
            {v: $v, pos: $q}
        } else if ($c =~ '^[a-z]$') {
            mut q = $p
            mut name = ""
            while ((char-at $chars $q) =~ '^[a-z]$') {
                $name = $name + (char-at $chars $q)
                $q += 1
            }
            if $name == "abs" {
                let o = (skip-ws $chars $q)
                if (char-at $chars $o) != "(" { error make {msg: "expected ("} }
                let r = (ev "expr" $chars ($o + 1) $a $b)
                let cl = (skip-ws $chars $r.pos)
                if (char-at $chars $cl) != ")" { error make {msg: "expected )"} }
                {v: (if $r.v < 0 { 0 - $r.v } else { $r.v }), pos: ($cl + 1)}
            } else if $name == "a" {
                {v: $a, pos: $q}
            } else if $name == "b" {
                {v: $b, pos: $q}
            } else {
                error make {msg: $"unknown name ($name)"}
            }
        } else {
            error make {msg: "unexpected character"}
        }
    } else {
        mut r = (ev "unary" $chars $pos $a $b)
        mut p = (skip-ws $chars $r.pos)
        while (char-at $chars $p) == "*" {
            let nx = (ev "unary" $chars ($p + 1) $a $b)
            $r = {v: ($r.v * $nx.v), pos: $nx.pos}
            $p = (skip-ws $chars $r.pos)
        }
        {v: $r.v, pos: $p}
    }
}

def evaluate [src: string, a: int, b: int] {
    let chars = ($src | split chars)
    let r = (ev "expr" $chars 0 $a $b)
    if (skip-ws $chars $r.pos) < ($chars | length) { error make {msg: "trailing input"} }
    $r.v
}

let a = -5
let b = 7
print (evaluate "abs(a * b)" $a $b)
