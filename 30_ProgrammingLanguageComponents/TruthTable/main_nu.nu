# Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no eval for expression strings, so the infix text (single-letter variables; & binds tighter than ^, ^ tighter
# than |; parentheses) is converted to postfix with a small shunting-yard loop and evaluated with a stack.

def prec [c: string] {
    if $c == "&" { 3 } else if $c == "^" { 2 } else { 1 }
}

def to_postfix [text: string] {
    mut out = []
    mut ops = []
    for c in ($text | split chars | where {|c| $c != " " }) {
        if $c == "(" {
            $ops = ($ops | append $c)
        } else if $c == ")" {
            while ($ops | last) != "(" {
                $out = ($out | append ($ops | last))
                $ops = ($ops | drop 1)
            }
            $ops = ($ops | drop 1)
        } else if $c in ["&", "^", "|"] {
            while ($ops | length) > 0 and ($ops | last) != "(" and (prec ($ops | last)) >= (prec $c) {
                $out = ($out | append ($ops | last))
                $ops = ($ops | drop 1)
            }
            $ops = ($ops | append $c)
        } else {
            $out = ($out | append $c)
        }
    }
    while ($ops | length) > 0 {
        $out = ($out | append ($ops | last))
        $ops = ($ops | drop 1)
    }
    $out
}

def eval_postfix [post: list<string>, vals: record] {
    mut stack = []
    for t in $post {
        if $t in ["&", "^", "|"] {
            let b = ($stack | last)
            let a = ($stack | drop 1 | last)
            $stack = ($stack | drop 2)
            let r = if $t == "&" { $a bit-and $b } else if $t == "^" { $a bit-xor $b } else { $a bit-or $b }
            $stack = ($stack | append $r)
        } else {
            $stack = ($stack | append ($vals | get $t))
        }
    }
    $stack | last
}

# Note (Nu): its own `input` waits for a console when stdin is a pipe, so findstr (Windows) or cat reads all of stdin first;
# the lines are then taken one per prompt.
let input_lines = ((if $nu.os-info.name == "windows" { ^findstr "^" } else { ^cat }) | lines | each {|l| $l | str trim })
mut next = 0
loop {
    print -n "\nBoolean expression: "
    let bexp = ($input_lines | get -o $next | default "")
    $next = $next + 1
    if $bexp == "" { break }
    let names = ($bexp | split chars | where {|c| $c =~ '[A-Za-z]' } | uniq)
    let post = (to_postfix $bexp)
    let n = ($names | length)
    print $"\n($names | str join ' ') : ($bexp)"
    for mask in 0..<(2 ** $n) {
        let values = (0..<$n | each {|i| ($mask bit-shr ($n - 1 - $i)) bit-and 1 })
        let vals = ($names | zip $values | reduce --fold {} {|it, acc| $acc | insert $it.0 $it.1 })
        print $"($values | str join ' ') : (eval_postfix $post $vals)"
    }
}
print "\nThank you"
