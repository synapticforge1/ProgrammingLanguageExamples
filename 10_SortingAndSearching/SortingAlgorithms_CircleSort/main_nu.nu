# Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Circle sort on the half-open range [lo, hi); returns { a, swaps }.
def circle-inner [arr: list<int>, lo: int, hi: int] {
    let n = $hi - $lo
    if $n < 2 { return { a: $arr, swaps: 0 } }
    mut a = $arr
    mut swaps = 0
    let m = ($n // 2)
    for i in 0..<$m {
        let p = $hi - ($i + 1)
        let q = $lo + $i
        let vp = ($a | get $p)
        let vq = ($a | get $q)
        if $vp < $vq {
            $a = ($a | update $p $vq | update $q $vp)
            $swaps = $swaps + 1
        }
    }
    if ($n mod 2) == 1 {
        let vp = ($a | get ($lo + $m))
        let vq = ($a | get ($lo + $m - 1))
        if $vp < $vq {
            $a = ($a | update ($lo + $m) $vq | update ($lo + $m - 1) $vp)
            $swaps = $swaps + 1
        }
    }
    let r1 = (circle-inner $a $lo ($lo + $m))
    let r2 = (circle-inner $r1.a ($lo + $m) $hi)
    { a: $r2.a, swaps: ($swaps + $r1.swaps + $r2.swaps) }
}

def sort-array [list: list<int>] {
    mut a = $list
    mut s = 1
    while $s != 0 {
        let r = (circle-inner $a 0 ($a | length))
        $a = $r.a
        $s = $r.swaps
    }
    $a
}

let a = [5 -1 101 -4 0 1 8 6 2 3]
print ($a | str join " ")
print (sort-array $a | str join " ")
