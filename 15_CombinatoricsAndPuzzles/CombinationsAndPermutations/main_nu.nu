# Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def perm [n: float, k: float] {
    mut result = 1.0
    mut i = 0.0
    while $i < $k {
        $result = $result * ($n - $i)
        $i = $i + 1.0
    }
    $result
}

def comb [n: float, k: float] {
    (perm $n $k) / (perm $k $k)
}

let P = 12.0
let C = 60.0
mut j = 1.0
mut k = 10.0
while $j < $P {
    print $"P\(($P),($j)\) = (perm $P $j | math floor | into int)"
    $j = $j + 1.0
}
while $k < $C {
    print $"C\(($C),($k)\) = (comb $C $k | math floor | into int)"
    $k = $k + 10.0
}
