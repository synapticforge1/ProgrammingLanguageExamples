# Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def quick-sort [list: list<int>] {
    if ($list | length) < 2 { return $list }
    let pivot = ($list | get (($list | length) // 2))
    let lo = ($list | where {|x| $x < $pivot})
    let eq = ($list | where {|x| $x == $pivot})
    let hi = ($list | where {|x| $x > $pivot})
    (quick-sort $lo) ++ $eq ++ (quick-sort $hi)
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (quick-sort $a))
