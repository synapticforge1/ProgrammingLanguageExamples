# Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
# Transliterated from main_py.py (Rosetta Code has no Nu solution; code_gen returns its code and state instead of mutating, so jump distances come from the lengths of the pieces). Task text: GFDL 1.3. See ATTRIBUTION.md.
const FETCH = 0
const STORE = 1
const PUSH = 2
const ADD = 3
const JMP = 18
const JZ = 19
const PRTC = 20
const PRTS = 21
const PRTI = 22
const HALT = 23

const NAMES = [fetch store push add sub mul div mod lt gt le ge eq ne and or neg not jmp jz prtc prts prti halt]

const NODE_NAMES = [Identifier String Integer Sequence If Prtc Prts Prti While Assign Negate Not Multiply Divide Mod Add Subtract Less LessEqual Greater GreaterEqual Equal NotEqual And Or]

# opcode of each operator node
const OPS = {
    Less: 8, Greater: 9, LessEqual: 10, GreaterEqual: 11, Equal: 12, NotEqual: 13, And: 14, Or: 15,
    Subtract: 4, Add: 3, Divide: 6, Multiply: 5, Mod: 7, Negate: 16, Not: 17
}

def fail [msg: string] {
    print $msg
    exit 1
}

# the four little-endian bytes of x
def word [x: int] {
    [($x bit-and 255) (($x bit-shr 8) bit-and 255) (($x bit-shr 16) bit-and 255) (($x bit-shr 24) bit-and 255)]
}

# the signed 32-bit word at code[at]
def read-int [code: list<int>, at: int] {
    let v = ($code | get $at) + (($code | get ($at + 1)) * 256) + (($code | get ($at + 2)) * 65536) + (($code | get ($at + 3)) * 16777216)
    if $v >= 2147483648 { $v - 4294967296 } else { $v }
}

# index of name in the list, appending it when new: {list, off}
def offset-of [items: list<string>, name: string] {
    let i = ($items | enumerate | where {|e| $e.item == $name } | get index)
    if ($i | is-empty) {
        {list: ($items | append $name), off: ($items | length)}
    } else {
        {list: $items, off: ($i | first)}
    }
}

# {node, pos}: the node read at line pos, and the position after it
def load-ast [lines: list<string>, pos: int] {
    let line = if $pos < ($lines | length) { $lines | get $pos | str trim } else { "" }
    let sp = ($line | str index-of " ")
    let name = if $sp < 0 { $line } else { $line | str substring 0..<$sp }
    if $name == ";" {
        return {node: null, pos: ($pos + 1)}
    }
    if not ($name in $NODE_NAMES) {
        fail $"Unknown token ($name)"
    }
    if $sp >= 0 {
        let value = ($line | str substring $sp.. | str trim --left)
        return {node: {t: $name, l: null, r: null, v: $value}, pos: ($pos + 1)}
    }
    let left = (load-ast $lines ($pos + 1))
    let right = (load-ast $lines $left.pos)
    {node: {t: $name, l: $left.node, r: $right.node, v: ""}, pos: $right.pos}
}

# {code, globals, strings}: the code for node x and the updated tables
def code-gen [x, globals: list<string>, strings: list<string>] {
    if $x == null {
        return {code: [], globals: $globals, strings: $strings}
    }
    match $x.t {
        "Identifier" => {
            let g = (offset-of $globals $x.v)
            {code: ([$FETCH] ++ (word $g.off)), globals: $g.list, strings: $strings}
        }
        "Integer" => {
            {code: ([$PUSH] ++ (word ($x.v | into int))), globals: $globals, strings: $strings}
        }
        "String" => {
            let s = (offset-of $strings $x.v)
            {code: ([$PUSH] ++ (word $s.off)), globals: $globals, strings: $s.list}
        }
        "Assign" => {
            let g = (offset-of $globals $x.l.v)
            let r = (code-gen $x.r $g.list $strings)
            {code: ($r.code ++ [$STORE] ++ (word $g.off)), globals: $r.globals, strings: $r.strings}
        }
        "If" => {
            let c = (code-gen $x.l $globals $strings)
            let t = (code-gen $x.r.l $c.globals $c.strings)
            let lt = ($t.code | length)
            if $x.r.r != null {
                let e = (code-gen $x.r.r $t.globals $t.strings)
                let le = ($e.code | length)
                {
                    code: ($c.code ++ [$JZ] ++ (word ($lt + 9)) ++ $t.code ++ [$JMP] ++ (word ($le + 4)) ++ $e.code)
                    globals: $e.globals
                    strings: $e.strings
                }
            } else {
                {code: ($c.code ++ [$JZ] ++ (word ($lt + 4)) ++ $t.code), globals: $t.globals, strings: $t.strings}
            }
        }
        "While" => {
            let c = (code-gen $x.l $globals $strings)
            let b = (code-gen $x.r $c.globals $c.strings)
            let lc = ($c.code | length)
            let lb = ($b.code | length)
            {
                code: ($c.code ++ [$JZ] ++ (word ($lb + 9)) ++ $b.code ++ [$JMP] ++ (word (0 - ($lc + $lb + 6))))
                globals: $b.globals
                strings: $b.strings
            }
        }
        "Sequence" => {
            let a = (code-gen $x.l $globals $strings)
            let b = (code-gen $x.r $a.globals $a.strings)
            {code: ($a.code ++ $b.code), globals: $b.globals, strings: $b.strings}
        }
        "Prtc" | "Prti" | "Prts" => {
            let a = (code-gen $x.l $globals $strings)
            let op = if $x.t == "Prtc" { $PRTC } else if $x.t == "Prti" { $PRTI } else { $PRTS }
            {code: ($a.code ++ [$op]), globals: $a.globals, strings: $a.strings}
        }
        "Negate" | "Not" => {
            let a = (code-gen $x.l $globals $strings)
            {code: ($a.code ++ [($OPS | get $x.t)]), globals: $a.globals, strings: $a.strings}
        }
        _ => {
            if not ($x.t in ($OPS | columns)) {
                fail $"error in code generator - found ($x.t), expecting operator"
            }
            let a = (code-gen $x.l $globals $strings)
            let b = (code-gen $x.r $a.globals $a.strings)
            {code: ($a.code ++ $b.code ++ [($OPS | get $x.t)]), globals: $b.globals, strings: $b.strings}
        }
    }
}

def list-code [code: list<int>, globals: list<string>, strings: list<string>] {
    mut out = [$"Datasize: ($globals | length) Strings: ($strings | length)"]
    for s in $strings {
        $out = ($out | append $s)
    }
    mut pc = 0
    while $pc < ($code | length) {
        let addr = ($pc | into string | fill --alignment right --width 4)
        let op = ($code | get $pc)
        $pc += 1
        if $op == $FETCH or $op == $STORE {
            $out = ($out | append $"($addr) ($NAMES | get $op) [(read-int $code $pc)]")
            $pc += 4
        } else if $op == $PUSH {
            $out = ($out | append $"($addr) push  (read-int $code $pc)")
            $pc += 4
        } else if $op == $JMP {
            let d = (read-int $code $pc)
            $out = ($out | append $"($addr) jmp    \(($d)\) ($pc + $d)")
            $pc += 4
        } else if $op == $JZ {
            let d = (read-int $code $pc)
            $out = ($out | append $"($addr) jz     \(($d)\) ($pc + $d)")
            $pc += 4
        } else if $op >= $ADD and $op <= $HALT {
            $out = ($out | append $"($addr) ($NAMES | get $op)")
        } else {
            fail $"list_code: Unknown opcode ($op)"
        }
    }
    print ($out | str join "\n")
}

def main [name?: string] {
    let file = if $name == null { "rsc/input.txt" } else { $name }
    if not ($file | path exists) { fail $"Can't open ($file)" }
    let lines = (open --raw $file | lines)
    let tree = (load-ast $lines 0)
    let g = (code-gen $tree.node [] [])
    list-code ($g.code ++ [$HALT]) $g.globals $g.strings
}
