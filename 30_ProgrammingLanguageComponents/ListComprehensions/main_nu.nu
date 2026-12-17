# Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no list-comprehension syntax: Triples1 uses nested each with flatten, Triples2 uses a bind helper, and
# Triples3 filters every ordered candidate.
def show [label: string, ts: list] {
    let body = ($ts | each {|t| $"\(($t.0), ($t.1), ($t.2)\)" } | str join ", ")
    print $"($label): [($body)]"
}

def bind [xs: any, f: closure] { $xs | each {|x| do $f $x } | flatten }

let n = 20

show "Triples1" (
    1..$n | each {|x| $x..$n | each {|y| $y..$n | each {|z|
        if ($x * $x + $y * $y == $z * $z) { [[$x $y $z]] } else { [] }
    } | flatten } | flatten } | flatten
)

show "Triples2" (
    bind (1..$n) {|x| bind ($x..$n) {|y| bind ($y..$n) {|z|
        if ($x * $x + $y * $y == $z * $z) { [[$x $y $z]] } else { [] }
    } } }
)

show "Triples3" (
    1..$n | each {|a| 1..$n | each {|b| 1..$n | each {|c| [$a $b $c] } } } | flatten | flatten
    | where {|t| ($t.0 * $t.0 + $t.1 * $t.1 == $t.2 * $t.2) and $t.0 <= $t.1 and $t.1 <= $t.2 }
)
