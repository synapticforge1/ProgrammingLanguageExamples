# Original benchmark from this collection (not a Rosetta Code task): Nsieve
# Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
# Nu lists are copied on every change, so a flags array of n entries cannot be updated in place. Same count, different
# route: the small primes up to sqrt(n) are found by trial division, their multiples are collected,
# and the primes below n are the numbers 2..n-1 that are not among them.
def nsieve [n: int] {
    let s = ($n - 1 | math sqrt | math floor | into int)
    let small = (2..$s | each {|i| if (2..<$i | each {|d| $i mod $d != 0 } | all {|b| $b }) { $i } else { null } } | compact)
    let composites = ($small | each {|p| 0..(($n - 1 - $p * $p) // $p) | each {|t| $p * $p + $t * $p } } | flatten | uniq | length)
    let count = ($n - 2 - $composites)
    print $"Primes up to ($n | into string | fill --alignment right --width 8) ($count | into string | fill --alignment right --width 8)"
}

def main [n?: int] {
    let n = $n | default 4
    for i in 0..2 {
        nsieve (10000 * (2 ** ($n - $i)))
    }
}
