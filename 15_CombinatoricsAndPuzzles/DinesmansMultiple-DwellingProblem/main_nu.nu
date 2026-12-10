# Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let names = [Baker Cooper Fletcher Miller Smith]

def permutations [items: list<int>]: nothing -> list<list<int>> {
    if ($items | length) <= 1 { return [$items] }
    mut out = []
    for i in 0..<($items | length) {
        let head = $items | get $i
        let rest = $items | enumerate | where index != $i | get item
        for p in (permutations $rest) {
            $out = ($out | append [([$head] | append $p)])
        }
    }
    $out
}

let solutions = permutations [1 2 3 4 5] | where {|p|
    let b = $p.0
    let c = $p.1
    let f = $p.2
    let m = $p.3
    let s = $p.4
    ($b != 5) and ($c != 1) and ($f != 1) and ($f != 5) and ($c < $m) and (($s - $f | math abs) > 1) and (($c - $f | math abs) > 1)
}

if ($solutions | is-empty) {
    print "No solution found."
} else {
    let p = $solutions | first
    for i in 0..<5 {
        print $"($names | get $i) ($p | get $i)"
    }
}
