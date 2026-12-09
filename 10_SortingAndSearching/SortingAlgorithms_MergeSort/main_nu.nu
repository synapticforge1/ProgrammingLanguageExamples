# Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def merge-lists [left: list<int>, right: list<int>] {
    mut out = []
    mut i = 0
    mut j = 0
    while $i < ($left | length) or $j < ($right | length) {
        if $i < ($left | length) and ($j >= ($right | length) or ($left | get $i) <= ($right | get $j)) {
            $out = ($out | append ($left | get $i))
            $i = $i + 1
        } else {
            $out = ($out | append ($right | get $j))
            $j = $j + 1
        }
    }
    $out
}

def merge-sort [list: list<int>] {
    let n = ($list | length)
    if $n < 2 {
        $list
    } else {
        let mid = $n // 2
        merge-lists (merge-sort ($list | first $mid)) (merge-sort ($list | skip $mid))
    }
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (merge-sort $a))
