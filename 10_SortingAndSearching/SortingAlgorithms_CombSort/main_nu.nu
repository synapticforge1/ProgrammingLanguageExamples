# Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sort-array [list: list<int>] {
    mut a = $list
    let n = ($a | length)
    mut gap = $n
    mut swapped = true
    while $gap > 1 or $swapped {
        $gap = ($gap * 10 // 13)
        if $gap == 9 or $gap == 10 { $gap = 11 }
        if $gap < 1 { $gap = 1 }
        $swapped = false
        mut i = 0
        while ($i + $gap) < $n {
            let j = $i + $gap
            let x = ($a | get $i)
            let y = ($a | get $j)
            if $x > $y {
                $a = ($a | update $i $y | update $j $x)
                $swapped = true
            }
            $i = $i + 1
        }
    }
    $a
}

let a = [4 65 2 -31 0 99 2 83 782 1]
print ($a | str join " ")
print (sort-array $a | str join " ")
