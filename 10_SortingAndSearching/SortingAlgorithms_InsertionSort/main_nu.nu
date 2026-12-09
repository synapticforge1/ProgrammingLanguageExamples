# Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def insertion-sort [list: list<int>] {
    mut a = $list
    let n = ($a | length)
    mut i = 1
    while $i < $n {
        let x = ($a | get $i)
        mut j = $i - 1
        while $j >= 0 and ($a | get $j) > $x {
            $a = ($a | update ($j + 1) ($a | get $j))
            $j = $j - 1
        }
        $a = ($a | update ($j + 1) $x)
        $i = $i + 1
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (insertion-sort $a))
