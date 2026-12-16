# Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
# Transliterated from main_py.py (Rosetta Code has no Nu solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
# An AST node is a record {op, value, left, right}; op is "n" for a number leaf.
# The parser state is one record {operstak, nodestak, expect_value} that each step takes and returns.

# precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
def stack-prec [op: string] {
    if $op == "(" { 0 } else if $op == "+" or $op == "-" { 2 } else { 3 }
}

# precedence an arriving operator reduces against (index 2 of main_py's tuple)
def arrive-prec [op: string] {
    if $op == "(" { 8 } else if $op == "+" or $op == "-" { 2 } else { 3 }
}

def redeuce [y: record, precidence: int] {
    mut y = $y
    while ($y.operstak | length) > 0 {
        let tail_oper = ($y.operstak | last)
        if (stack-prec $tail_oper) < $precidence { break }
        let vrgt = ($y.nodestak | last)
        let vlft = ($y.nodestak | drop 1 | last)
        $y.operstak = ($y.operstak | drop 1)
        $y.nodestak = ($y.nodestak | drop 2 | append {op: $tail_oper, value: 0.0, left: $vlft, right: $vrgt})
    }
    $y
}

def syntax-err [char: string] {
    print $"parse error - near operator \"($char)\""
}

# a number or the first symbol of an expression: state1 versus state2 decides what is legal
def feed-value [y: record, val_strg: string] {
    if not $y.expect_value { syntax-err $val_strg; return $y }
    {operstak: $y.operstak, nodestak: ($y.nodestak | append {op: "n", value: ($val_strg | into float), left: null, right: null}), expect_value: false}
}

def feed-op [y: record, operchar: string] {
    if $y.expect_value { syntax-err $operchar; return $y }
    let r = (redeuce $y (arrive-prec $operchar))
    {operstak: ($r.operstak | append $operchar), nodestak: $r.nodestak, expect_value: true}
}

def feed-open [y: record, operchar: string] {
    if not $y.expect_value { syntax-err $operchar; return $y }
    let r = (redeuce $y (arrive-prec $operchar))
    {operstak: ($r.operstak | append $operchar), nodestak: $r.nodestak, expect_value: true}
}

def feed-close [y: record, operchar: string] {
    if $y.expect_value { syntax-err $operchar; return $y }
    let r = (redeuce $y 1)
    mut ops = $r.operstak
    if ($ops | length) > 0 {
        $ops = ($ops | drop 1)   # pop off open parenthesis
    } else {
        print "Error - no open parenthesis matches close parens."
    }
    {operstak: $ops, nodestak: $r.nodestak, expect_value: false}
}

def lex [exprssn: string] {
    mut y = {operstak: [], nodestak: [], expect_value: true}
    mut bgn = -1
    mut cp = -1
    for c in ($exprssn | split chars) {
        $cp += 1
        if $c in ["+" "-" "/" "*" "(" ")"] {
            if $bgn >= 0 {
                $y = (feed-value $y ($exprssn | str substring $bgn..<$cp))
                $bgn = -1
            }
            if $c == "(" { $y = (feed-open $y $c) } else if $c == ")" { $y = (feed-close $y $c) } else { $y = (feed-op $y $c) }
        } else if $c == " " or $c == "\t" {
            if $bgn >= 0 {
                $y = (feed-value $y ($exprssn | str substring $bgn..<$cp))
                $bgn = -1
            }
        } else if $c in ["0" "1" "2" "3" "4" "5" "6" "7" "8" "9"] {
            if $bgn < 0 { $bgn = $cp }
        } else {
            print "Invalid character in expression"
            if $bgn >= 0 {
                $y = (feed-value $y ($exprssn | str substring $bgn..<$cp))
                $bgn = -1
            }
        }
    }
    if $bgn >= 0 {
        $y = (feed-value $y ($exprssn | str substring $bgn..<($cp + 1)))
    }
    let r = (redeuce $y 0)
    $r.nodestak | last
}

def evaluate [n: record] {
    if $n.op == "n" { return $n.value }
    let a = (evaluate $n.left)
    let b = (evaluate $n.right)
    match $n.op {
        "+" => ($a + $b)
        "-" => ($a - $b)
        "*" => ($a * $b)
        _ => ($a / $b)
    }
}

def fmt [x: float] {
    if $x == ($x | math floor) { $x | into int | into string } else { $x | into string }
}

let expr = "(1+3)*7"
let ast_tree = (lex $expr)
print $"($expr) = (fmt (evaluate $ast_tree))"
