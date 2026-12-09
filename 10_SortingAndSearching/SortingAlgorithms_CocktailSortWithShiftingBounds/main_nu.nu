# Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sort-array [list: list<int>] {
    mut a = $list
    mut b = 0
    mut e = ($a | length) - 1
    while $b <= $e {
        mut nb = $e
        mut ne = $b
        mut i = $b
        while $i < $e {
            let x = ($a | get $i)
            let y = ($a | get ($i + 1))
            if $x > $y {
                $a = ($a | update $i $y | update ($i + 1) $x)
                $ne = $i
            }
            $i = $i + 1
        }
        $e = $ne
        $i = $e - 1
        while $i >= $b {
            let x = ($a | get $i)
            let y = ($a | get ($i + 1))
            if $x > $y {
                $a = ($a | update $i $y | update ($i + 1) $x)
                $nb = $i
            }
            $i = $i - 1
        }
        $b = $nb + 1
    }
    $a
}

let a = [7 6 5 9 8 4 3 1 2 0]
print ($a | str join " ")
print (sort-array $a | str join " ")
