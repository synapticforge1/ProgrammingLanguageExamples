# Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def bubble-sort [list: list<int>] {
    mut a = $list
    mut n = ($a | length)
    mut swapped = true
    while $swapped and $n > 1 {
        $swapped = false
        for i in 1..<$n {
            let prev = ($a | get ($i - 1))
            let cur = ($a | get $i)
            if $cur < $prev {
                $a = ($a | update $i $prev | update ($i - 1) $cur)
                $swapped = true
            }
        }
        $n = $n - 1
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (bubble-sort $a))
