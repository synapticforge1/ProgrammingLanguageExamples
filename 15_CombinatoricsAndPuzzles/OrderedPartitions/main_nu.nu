# Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
# Transliterated from main_kt.kt (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Returns the next permutation of the list, or null after the last one.
def next-perm [perm: list<int>] {
    let size = ($perm | length)
    mut k = $size - 2
    loop {
        if $k < 0 { break }
        if ($perm | get $k) < ($perm | get ($k + 1)) { break }
        $k -= 1
    }
    if $k < 0 { return null }
    mut l = $size - 1
    while ($perm | get $l) <= ($perm | get $k) { $l -= 1 }
    let a = ($perm | get $k)
    let b = ($perm | get $l)
    let swapped = ($perm | update $k $b | update $l $a)
    let head = ($swapped | first ($k + 1))
    let tail = ($swapped | skip ($k + 1) | reverse)
    $head | append $tail
}

def is-monotonic [list: list<int>] {
    $list | window 2 | all {|p| $p.0 <= $p.1 }
}

def show [list: list<any>] { "[" + ($list | each { into string } | str join ', ') + "]" }

def partitions [sizes: list<int>] {
    print $"\npartitions\((show $sizes)) -> \n"
    let total = ($sizes | math sum)
    mut perm = (if $total == 0 { [] } else { 1..$total | each { $in } })
    loop {
        mut rows = []
        mut sum = 0
        mut valid = true
        for size in $sizes {
            let sl = ($perm | skip $sum | first $size)
            if not (is-monotonic $sl) {
                $valid = false
                break
            }
            $rows = ($rows | append (show $sl))
            $sum += $size
        }
        if $valid { print $"    [($rows | str join ', ')]" }
        let nxt = (next-perm $perm)
        if $nxt == null { break }
        $perm = $nxt
    }
}

print "Tests of the partitions function:"
partitions [2, 0, 2]
partitions [1, 1, 1]
