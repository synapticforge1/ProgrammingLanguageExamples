# Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def stooge-sort-range [list: list<int>, i: int, j: int] {
    mut a = $list
    if ($a | get $j) < ($a | get $i) {
        let x = ($a | get $i)
        $a = ($a | update $i ($a | get $j) | update $j $x)
    }
    if ($j - $i) > 1 {
        let t = (($j - $i + 1) // 3)
        $a = (stooge-sort-range $a $i ($j - $t))
        $a = (stooge-sort-range $a ($i + $t) $j)
        $a = (stooge-sort-range $a $i ($j - $t))
    }
    $a
}

def stooge-sort [list: list<int>] {
    stooge-sort-range $list 0 (($list | length) - 1)
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (stooge-sort $a))
