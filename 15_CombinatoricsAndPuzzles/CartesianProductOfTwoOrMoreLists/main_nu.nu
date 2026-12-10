# Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
# Transliterated from main_py.py (Rosetta Code has no Nushell solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def cartesian-product [lists: list] {
    if ($lists | is-empty) { return [] }
    mut res = ($lists | first | each {|i| [$i] })
    for l in ($lists | skip 1) {
        mut tmp = []
        for r in $res {
            for el in $l {
                $tmp = ($tmp | append [($r | append $el)])
            }
        }
        $res = $tmp
    }
    $res
}

def show [l: list] { "[" + ($l | each {|x| $x | into string } | str join ", ") + "]" }

let cases = [
    [[1 2] [3 4]]
    [[3 4] [1 2]]
    [[1 2] []]
    [[] [1 2]]
    [[1776 1789] [7 12] [4 14 23] [0 1]]
    [[1 2 3] [30] [500 100]]
    [[1 2 3] [] [500 100]]
]
for c in $cases {
    print ($c | each {|l| show $l } | str join " x ")
    print ("[" + (cartesian-product $c | each {|t| show $t } | str join ", ") + "]")
    print ""
}
