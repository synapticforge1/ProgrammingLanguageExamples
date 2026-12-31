# Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let costs = [
    [16 16 13 22 17]
    [14 14 13 19 15]
    [19 19 20 23 50]
    [50 12 50 15 11]
]
let big = 2147483647

# penalty, lowest cost and position of the lowest cost for row or column j
def diff [j: int, len: int, is_row: bool, row_done: list<bool>, col_done: list<bool>] {
    mut min1 = $big
    mut min2 = $big
    mut min_p = -1
    for i in 0..<$len {
        let done = if $is_row { $col_done | get $i } else { $row_done | get $i }
        if $done { continue }
        let c = if $is_row { $costs | get $j | get $i } else { $costs | get $i | get $j }
        if $c < $min1 {
            $min2 = $min1
            $min1 = $c
            $min_p = $i
        } else if $c < $min2 {
            $min2 = $c
        }
    }
    [($min2 - $min1) $min1 $min_p]
}

def max_penalty [len1: int, len2: int, is_row: bool, row_done: list<bool>, col_done: list<bool>] {
    mut md = (-$big - 1)
    mut pc = -1
    mut pm = -1
    mut mc = -1
    for i in 0..<$len1 {
        let done = if $is_row { $row_done | get $i } else { $col_done | get $i }
        if $done { continue }
        let res = (diff $i $len2 $is_row $row_done $col_done)
        if ($res | get 0) > $md {
            $md = ($res | get 0)   # max diff
            $pm = $i               # pos of max diff
            $mc = ($res | get 1)   # min cost
            $pc = ($res | get 2)   # pos of min cost
        }
    }
    if $is_row { [$pm $pc $mc $md] } else { [$pc $pm $mc $md] }
}

def next_cell [n_rows: int, n_cols: int, row_done: list<bool>, col_done: list<bool>] {
    let res1 = (max_penalty $n_rows $n_cols true $row_done $col_done)
    let res2 = (max_penalty $n_cols $n_rows false $row_done $col_done)
    if ($res1 | get 3) == ($res2 | get 3) {
        if ($res1 | get 2) < ($res2 | get 2) { $res1 } else { $res2 }
    } else if ($res1 | get 3) > ($res2 | get 3) {
        $res2
    } else {
        $res1
    }
}

def main [] {
    mut supply = [50 60 50 50]
    mut demand = [30 20 70 30 60]
    let n_rows = ($supply | length)
    let n_cols = ($demand | length)
    mut row_done = (0..<$n_rows | each { false })
    mut col_done = (0..<$n_cols | each { false })
    mut results = (0..<$n_rows | each { 0..<$n_cols | each { 0 } })
    mut supply_left = ($supply | math sum)
    mut total_cost = 0
    while $supply_left > 0 {
        let cell = (next_cell $n_rows $n_cols $row_done $col_done)
        let r = ($cell | get 0)
        let c = ($cell | get 1)
        let q = ([($demand | get $c) ($supply | get $r)] | math min)
        $demand = ($demand | update $c (($demand | get $c) - $q))
        if ($demand | get $c) == 0 { $col_done = ($col_done | update $c true) }
        $supply = ($supply | update $r (($supply | get $r) - $q))
        if ($supply | get $r) == 0 { $row_done = ($row_done | update $r true) }
        $results = ($results | update $r ($results | get $r | update $c $q))
        $supply_left = $supply_left - $q
        $total_cost = $total_cost + $q * ($costs | get $r | get $c)
    }

    print "    A   B   C   D   E"
    let names = [W X Y Z]
    for i in 0..<$n_rows {
        let cells = ($results | get $i | each {|item| $"  ($item | into string | fill --alignment right --width 2)" } | str join "")
        print $"($names | get $i)($cells)"
    }
    print $"\nTotal Cost = ($total_cost)"
}
