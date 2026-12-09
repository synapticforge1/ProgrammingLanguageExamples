# Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def in-order [a: list<int>] {
    let n = ($a | length)
    mut i = 1
    mut ok = true
    while $ok and $i < $n {
        if ($a | get ($i - 1)) > ($a | get $i) {
            $ok = false
        }
        $i = $i + 1
    }
    $ok
}

def next-permutation [list: list<int>] {
    mut a = $list
    let n = ($a | length)
    mut i = $n - 2
    while $i >= 0 and ($a | get $i) >= ($a | get ($i + 1)) {
        $i = $i - 1
    }
    if $i < 0 {
        $a | reverse
    } else {
        mut j = $n - 1
        while ($a | get $j) <= ($a | get $i) {
            $j = $j - 1
        }
        let x = ($a | get $i)
        let y = ($a | get $j)
        $a = ($a | update $i $y | update $j $x)
        ($a | first ($i + 1)) ++ ($a | skip ($i + 1) | reverse)
    }
}

def permutation-sort [list: list<int>] {
    mut a = $list
    while not (in-order $a) {
        $a = (next-permutation $a)
    }
    $a
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83]
print (show $a)
print (show (permutation-sort $a))
