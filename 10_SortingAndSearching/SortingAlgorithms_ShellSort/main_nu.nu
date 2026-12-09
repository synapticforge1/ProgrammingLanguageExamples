# Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def shell-sort [list: list<int>] {
    mut a = $list
    let n = ($a | length)
    mut h = ($n // 2)
    while $h > 0 {
        for i in $h..<$n {
            let t = ($a | get $i)
            mut j = $i
            while ($j >= $h) and (($a | get ($j - $h)) > $t) {
                $a = ($a | update $j ($a | get ($j - $h)))
                $j = $j - $h
            }
            $a = ($a | update $j $t)
        }
        $h = $h // 2
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (shell-sort $a))
