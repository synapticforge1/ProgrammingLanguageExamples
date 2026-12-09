# Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def gnome-sort [list: list<int>] {
    mut a = $list
    let n = ($a | length)
    mut i = 1
    mut j = 2
    while $i < $n {
        let prev = ($a | get ($i - 1))
        let cur = ($a | get $i)
        if $prev <= $cur {
            $i = $j
            $j = $j + 1
        } else {
            $a = ($a | update $i $prev | update ($i - 1) $cur)
            $i = $i - 1
            if $i == 0 {
                $i = $j
                $j = $j + 1
            }
        }
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (gnome-sort $a))
