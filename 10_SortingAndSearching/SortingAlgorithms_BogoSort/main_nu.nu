# Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Deterministic LCG shared by every language version of this example.
def is-sorted [a: list<int>] {
    let n = ($a | length)
    mut ok = true
    for i in 1..<$n {
        if ($a | get $i) < ($a | get ($i - 1)) { $ok = false }
    }
    $ok
}

def bogosort [list: list<int>] {
    mut a = $list
    mut state = 12345
    mut count = 0
    while not (is-sorted $a) {
        # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
        for i in (1..(($a | length) - 1) | reverse) {
            $state = (($state * 1664525 + 1013904223) mod 4294967296)
            let j = (($state bit-shr 16) mod ($i + 1))
            let t = ($a | get $i)
            $a = ($a | update $i ($a | get $j) | update $j $t)
        }
        $count = $count + 1
    }
    { sorted: $a, count: $count }
}

let a = [4 2 5 1 3 2]
print ($a | str join " ")
let r = (bogosort $a)
print ($r.sorted | str join " ")
