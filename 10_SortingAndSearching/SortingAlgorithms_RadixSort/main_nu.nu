# Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
# Written for this collection from the task description (Rosetta Code has no Nu solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
# LSD radix sort (base 10); values are offset by the minimum so negatives work.
def radix-sort [list: list<int>] {
    let mn = ($list | math min)
    let mx = ($list | math max)
    mut a = $list
    mut e = 1
    while (($mx - $mn) // $e) > 0 {
        let cur = $a
        let ee = $e
        $a = (0..9 | each {|d| $cur | where {|x| ((($x - $mn) // $ee) mod 10) == $d } } | flatten)
        $e = $e * 10
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (radix-sort $a))
