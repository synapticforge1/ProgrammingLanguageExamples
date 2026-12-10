# Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
# Transliterated from main_py.py.
# Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
# The "NumPy engine" is replaced by: structure scan (window/all, math min/max) + a base-256 LSD
# radix sort built from `group-by` (dense non-negative range) or Nu's built-in `sort` otherwise.
# Nu lists are immutable, so the sorts return new lists.

def builtin_sort [a: list<int>] {
    $a | sort
}

def radix_sort [a: list<int>, mx: int] {
    mut cur = $a
    mut div = 1
    while ($mx // $div) > 0 {
        let d = $div
        $cur = (
            $cur
            | group-by --to-table {|v| ($v // $d) mod 256 }
            | rename group items
            | sort-by {|r| $r.group | into int }
            | get items
            | flatten
        )
        $div = $div * 256
    }
    $cur
}

def engine_sort [a: list<int>] {
    let n = ($a | length)
    let pairs = ($a | window 2)
    if ($pairs | all {|p| $p.0 <= $p.1 }) { return $a }
    if ($pairs | all {|p| $p.0 >= $p.1 }) { return ($a | reverse) }
    let mn = ($a | math min)
    let mx = ($a | math max)
    if ($mx - $mn) < ($n * 5) and $mn >= 0 {
        radix_sort $a $mx
    } else {
        builtin_sort $a
    }
}

def hybrid_sort [a: list<int>] {
    let n = ($a | length)
    if $n < 10000 { return (builtin_sort $a) }
    let f = ($a | get 0)
    let m = ($a | get ($n // 2))
    let l = ($a | get ($n - 1))
    let structured = (($f <= $m and $m <= $l) or ($f >= $m and $m >= $l))
    if $structured { builtin_sort $a } else { engine_sort $a }
}

def make_data [scene: int, size: int] {
    if $scene == 0 {
        0..<$size | each {|i| 1 }
    } else if $scene == 1 {
        0..<$size | each {|i| $i }
    } else if $scene == 2 {
        # Park-Miller minstd: s = s * 48271 mod 2147483647, starting at 1 ; value = s mod (size + 1)
        generate {|s|
            let nx = (($s * 48271) mod 2147483647)
            { out: ($nx mod ($size + 1)), next: $nx }
        } 1 | first $size
    } else {
        0..<$size | each {|i| $size - $i }
    }
}

def pad [s: string, w: int] {
    $s | fill --alignment left --width $w
}

def fmt_secs [d: duration] {
    let t = ((($d | into int) / 100000) | math round | into int)   # units of 0.0001 s
    let whole = ($t // 10000)
    let frac = (($t mod 10000) | into string | fill --alignment right --character '0' --width 4)
    $"($whole).($frac)"
}

def is_sorted [a: list<int>] {
    $a | window 2 | all {|p| $p.0 <= $p.1 }
}

def main [] {
    let sizes = [1000 10000 100000 1000000]
    let scenes = [ones ascending random descending]
    let names = [nu_sort_builtin RADIX_ENGINE NU_HYBRID]
    print -e ((pad "Algorithm" 20) + ($sizes | each {|s| " " + (pad ($s | into string) 10) } | str join))
    for sc in 0..3 {
        let scene = ($scenes | get $sc)
        print -e $"\n--- Data: ($scene) ---"
        mut first = [[] [] [] []]              # the first algorithm's result for each size
        mut agree = [true true true true]      # every result so far sorted and equal to the first
        for al in 0..2 {
            mut row = (pad ($names | get $al) 20)
            for si in 0..3 {
                let n = ($sizes | get $si)
                let d = (make_data $sc $n)
                let s1 = ($d | math sum)
                let t0 = (date now)
                let r = (if $al == 0 { builtin_sort $d } else if $al == 1 { engine_sort $d } else { hybrid_sort $d })
                let el = ((date now) - $t0)
                let good = ((($r | length) == $n) and ($r | math sum) == $s1 and (is_sorted $r))
                if not $good { $agree = ($agree | update $si false) }
                if $al == 0 {
                    $first = ($first | update $si $r)
                } else if $r != ($first | get $si) {
                    $agree = ($agree | update $si false)
                }
                $row = $row + (pad (fmt_secs $el) 11)
            }
            print -e $row
        }
        for si in 0..3 {
            let n = ($sizes | get $si)
            if not ($agree | get $si) {
                print $"MISMATCH in ($scene) ($n)"
                exit 1
            }
            let f = ($first | get $si)
            print $"((pad $scene 10)) ($n | into string | fill --alignment right --width 7): sorted, sum ($f | math sum), min ($f | first), max ($f | last)"
        }
    }
    print "All sorts agree."
}
