# Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sift-down [list: list<int>, start: int, last: int] {
    mut a = $list
    mut root = $start
    mut running = true
    while $running and ($root * 2 + 1) <= $last {
        let child = $root * 2 + 1
        mut target = $root
        if ($a | get $target) < ($a | get $child) {
            $target = $child
        }
        if ($child + 1) <= $last and ($a | get $target) < ($a | get ($child + 1)) {
            $target = $child + 1
        }
        if $target == $root {
            $running = false
        } else {
            let x = ($a | get $root)
            let y = ($a | get $target)
            $a = ($a | update $root $y | update $target $x)
            $root = $target
        }
    }
    $a
}

def heap-sort [list: list<int>] {
    mut a = $list
    let n = ($a | length)
    mut start = ($n - 2) // 2
    while $start >= 0 {
        $a = (sift-down $a $start ($n - 1))
        $start = $start - 1
    }
    mut last = $n - 1
    while $last > 0 {
        let x = ($a | get 0)
        let y = ($a | get $last)
        $a = ($a | update 0 $y | update $last $x)
        $last = $last - 1
        $a = (sift-down $a 0 $last)
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (heap-sort $a))
