# Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sort-array [list: list<int>] {
    mut a = $list
    mut lo = 0
    mut hi = ($a | length) - 1
    mut swapped = true
    while $swapped {
        $swapped = false
        mut i = $lo
        while $i < $hi {
            let x = ($a | get $i)
            let y = ($a | get ($i + 1))
            if $x > $y {
                $a = ($a | update $i $y | update ($i + 1) $x)
                $swapped = true
            }
            $i = $i + 1
        }
        if not $swapped { break }
        $swapped = false
        $hi = $hi - 1
        $i = $hi - 1
        while $i >= $lo {
            let x = ($a | get $i)
            let y = ($a | get ($i + 1))
            if $x > $y {
                $a = ($a | update $i $y | update ($i + 1) $x)
                $swapped = true
            }
            $i = $i - 1
        }
        $lo = $lo + 1
    }
    $a
}

let a = [4 65 2 -31 0 99 2 83 782 1]
print ($a | str join " ")
print (sort-array $a | str join " ")
