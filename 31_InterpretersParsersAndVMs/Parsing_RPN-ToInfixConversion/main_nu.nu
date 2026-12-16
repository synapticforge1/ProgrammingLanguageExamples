# Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def parse-rpn [e: string] {
    let ops = {"^": [4 true], "*": [3 false], "/": [3 false], "+": [2 false], "-": [2 false]}
    mut stack = []
    print "TOKEN  STACK"
    for tok in ($e | split row " ") {
        if $tok in $ops {
            let p = ($ops | get $tok | get 0)
            let r_assoc = ($ops | get $tok | get 1)
            let n = ($stack | length)
            let rhs = ($stack | get ($n - 1))
            let lhs = ($stack | get ($n - 2))
            mut l = $lhs.expr
            if $lhs.prec < $p or ($lhs.prec == $p and $r_assoc) {
                $l = $"\(($l)\)"
            }
            mut r = $rhs.expr
            if $rhs.prec < $p or ($rhs.prec == $p and (not $r_assoc)) {
                $r = $"\(($r)\)"
            }
            $stack = ($stack | drop 2 | append {prec: $p, expr: $"($l) ($tok) ($r)", rep: $"Node\(($rhs.rep),'($tok)',($lhs.rep)\)"})
        } else {
            $stack = ($stack | append {prec: 9, expr: $tok, rep: $"'($tok)'"})
        }
        print $"($tok | fill -w 7)[($stack | get rep | str join ', ')]"
    }
    $stack | get 0 | get expr
}

let tests = ["3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"]
for i in 0..<($tests | length) {
    let t = ($tests | get $i)
    if $i > 0 { print "" }
    let result = (parse-rpn $t)
    print $"Input:  ($t)"
    print $"Output: ($result)"
}
