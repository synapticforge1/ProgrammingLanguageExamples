# Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def flip [list: list<int>, k: int] {
    (($list | first ($k + 1) | reverse) ++ ($list | skip ($k + 1)))
}

def pancake-sort [list: list<int>] {
    mut a = $list
    mut top = ($a | length)
    while $top > 1 {
        mut mx = 0
        mut i = 1
        while $i < $top {
            if ($a | get $i) > ($a | get $mx) {
                $mx = $i
            }
            $i = $i + 1
        }
        if $mx != ($top - 1) {
            if $mx > 0 {
                $a = (flip $a $mx)
            }
            $a = (flip $a ($top - 1))
        }
        $top = $top - 1
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (pancake-sort $a))
