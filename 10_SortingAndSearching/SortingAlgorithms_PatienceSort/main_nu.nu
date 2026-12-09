# Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def patience-sort [list: list<int>] {
    mut piles: list<list<int>> = []
    for x in $list {
        mut placed = false
        mut p = 0
        while (not $placed) and $p < ($piles | length) {
            if ($piles | get $p | last) >= $x {
                $piles = ($piles | update $p (($piles | get $p) | append $x))
                $placed = true
            }
            $p = $p + 1
        }
        if not $placed {
            $piles = ($piles | append [[$x]])
        }
    }
    mut out = []
    while ($piles | length) > 0 {
        mut best = 0
        mut q = 1
        while $q < ($piles | length) {
            if ($piles | get $q | last) < ($piles | get $best | last) {
                $best = $q
            }
            $q = $q + 1
        }
        let pile = ($piles | get $best)
        $out = ($out | append ($pile | last))
        if ($pile | length) == 1 {
            $piles = ($piles | drop nth $best)
        } else {
            $piles = ($piles | update $best ($pile | drop 1))
        }
    }
    $out
}

def show [list: list<int>] { $list | each { into string } | str join ' ' }

let a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print (show $a)
print (show (patience-sort $a))
