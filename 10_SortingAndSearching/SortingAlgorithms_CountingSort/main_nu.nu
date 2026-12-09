# Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sort-array [list: list<int>] {
    let lo = ($list | math min)
    let hi = ($list | math max)
    mut count = (0..($hi - $lo) | each { 0 })
    for v in $list {
        let k = $v - $lo
        $count = ($count | update $k (($count | get $k) + 1))
    }
    mut out = []
    for k in 0..($hi - $lo) {
        let c = ($count | get $k)
        if $c > 0 {
            $out = ($out | append (1..$c | each { $lo + $k }))
        }
    }
    $out
}

let a = [4 65 2 -31 0 99 2 83 782 1]
print ($a | str join " ")
print (sort-array $a | str join " ")
