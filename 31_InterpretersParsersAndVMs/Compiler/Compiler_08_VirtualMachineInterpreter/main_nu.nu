# Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
const FETCH = 0
const STORE = 1
const PUSH = 2
const ADD = 3
const SUB = 4
const MUL = 5
const DIV = 6
const MOD = 7
const LT = 8
const GT = 9
const LE = 10
const GE = 11
const EQ = 12
const NE = 13
const AND = 14
const OR = 15
const NEG = 16
const NOT = 17
const JMP = 18
const JZ = 19
const PRTC = 20
const PRTS = 21
const PRTI = 22
const HALT = 23

const NAMES = [fetch store push add sub mul div mod lt gt le ge eq ne and or neg not jmp jz prtc prts prti halt]

def fail [msg: string] {
    print $msg
    exit 1
}

# the four little-endian bytes of a 32-bit word
def word_bytes [x: int] {
    0..3 | each {|i| ($x bit-shr (8 * $i)) bit-and 255 }
}

# the signed 32-bit word at code[pc]
def bytes_to_int [code: list<int>, pc: int] {
    let v = ($code | get $pc) + ($code | get ($pc + 1)) * 256 + ($code | get ($pc + 2)) * 65536 + ($code | get ($pc + 3)) * 16777216
    if $v >= 2147483648 { $v - 4294967296 } else { $v }
}

def str_trans [srce: string] {
    let chars = ($srce | split chars)
    mut dest = ""
    mut i = 0
    while $i < ($chars | length) {
        if ($chars | get $i) == "\\" and ($i + 1) < ($chars | length) {
            if ($chars | get ($i + 1)) == "n" {
                $dest += "\n"
                $i += 2
            } else if ($chars | get ($i + 1)) == "\\" {
                $dest += "\\"
                $i += 2
            } else {
                $dest += "\\"
                $i += 1
            }
        } else {
            $dest += ($chars | get $i)
            $i += 1
        }
    }
    $dest
}

def run_vm [code: list<int>, string_pool: list<string>, data_size: int] {
    mut stack = (0..$data_size | each { 0 })
    mut pc = 0
    mut out = ""
    loop {
        let op = ($code | get $pc)
        $pc += 1
        let n = ($stack | length)
        if $op == $FETCH {
            $stack = ($stack | append ($stack | get (bytes_to_int $code $pc)))
            $pc += 4
        } else if $op == $STORE {
            let v = ($stack | last)
            $stack = ($stack | drop 1 | update (bytes_to_int $code $pc) $v)
            $pc += 4
        } else if $op == $PUSH {
            $stack = ($stack | append (bytes_to_int $code $pc))
            $pc += 4
        } else if $op == $NEG {
            $stack = ($stack | update ($n - 1) (0 - ($stack | last)))
        } else if $op == $NOT {
            $stack = ($stack | update ($n - 1) (if ($stack | last) == 0 { 1 } else { 0 }))
        } else if $op == $JMP {
            $pc += (bytes_to_int $code $pc)
        } else if $op == $JZ {
            let v = ($stack | last)
            $stack = ($stack | drop 1)
            if $v != 0 { $pc += 4 } else { $pc += (bytes_to_int $code $pc) }
        } else if $op == $PRTC {
            $out += (char --integer ($stack | last))
            $stack = ($stack | drop 1)
        } else if $op == $PRTS {
            $out += ($string_pool | get ($stack | last))
            $stack = ($stack | drop 1)
        } else if $op == $PRTI {
            $out += ($stack | last | into string)
            $stack = ($stack | drop 1)
        } else if $op == $HALT {
            break
        } else {
            # binary operators: the top two entries
            let a = ($stack | get ($n - 2))
            let b = ($stack | last)
            let r = if $op == $ADD { $a + $b } else if $op == $SUB { $a - $b } else if $op == $MUL { $a * $b } else if $op == $DIV {
                # use C like division semantics
                ($a / $b | into int)
            } else if $op == $MOD { $a mod $b } else if $op == $LT { if $a < $b { 1 } else { 0 } } else if $op == $GT {
                if $a > $b { 1 } else { 0 }
            } else if $op == $LE { if $a <= $b { 1 } else { 0 } } else if $op == $GE { if $a >= $b { 1 } else { 0 } } else if $op == $EQ {
                if $a == $b { 1 } else { 0 }
            } else if $op == $NE { if $a != $b { 1 } else { 0 } } else if $op == $AND {
                if $a != 0 and $b != 0 { 1 } else { 0 }
            } else { if $a != 0 or $b != 0 { 1 } else { 0 } }
            $stack = ($stack | drop 1 | update ($n - 2) $r)
        }
    }
    $out
}

def main [name?: string] {
    let file = if $name == null { "rsc/input.txt" } else { $name }
    if not ($file | path exists) { fail $"Can't open ($file)" }
    let lines = (open --raw $file | lines)
    if ($lines | is-empty) { fail "empty line" }
    let first = ($lines | first | split row -r '\s+' | where {|w| $w != "" })
    let data_size = ($first | get 1 | into int)
    let n_strings = ($first | get 3 | into int)

    mut string_pool = []
    for i in 0..<$n_strings {
        $string_pool = ($string_pool | append (str_trans ($lines | get ($i + 1) | str trim | str trim --char '"')))
    }

    mut code = []
    for line in ($lines | skip (1 + $n_strings)) {
        let parts = ($line | str trim | split row -r '\s+')
        if ($parts | get 0) == "" { continue }
        let offset = ($parts | get 0 | into int)
        let instr = ($parts | get 1)
        let opcode = ($NAMES | enumerate | where item == $instr | get index | get -o 0)
        if $opcode == null { fail $"Unknown instruction ($instr) at ($offset)" }
        $code = ($code | append $opcode)
        if $opcode == $JMP or $opcode == $JZ {
            let p = ($parts | get 3 | into int)
            $code = ($code | append (word_bytes ($p - ($offset + 1))))
        } else if $opcode == $PUSH {
            $code = ($code | append (word_bytes ($parts | get 2 | into int)))
        } else if $opcode == $FETCH or $opcode == $STORE {
            $code = ($code | append (word_bytes ($parts | get 2 | str trim --char '[' | str trim --char ']' | into int)))
        }
    }
    print -n (run_vm $code $string_pool $data_size)
}
