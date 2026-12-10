# Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
# Transliterated from main_py.py (Rosetta Code has no Nushell solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The grid is a flat list of 100 one-letter strings and the random generator state is passed along explicitly.
# For speed (Nushell is slow at the 12 million position tests this task needs): the word list is kept in
# chunks so that a swap does not copy 25000 strings, and positions that fail the bounds test (which never
# change anything in the Python version) are skipped through a table of the valid positions per word length
# and direction, visited in the same order as the Python loops.

const DIRS = [[1 0] [0 1] [1 1] [1 -1] [-1 0] [0 -1] [-1 -1] [-1 1]]
const N = 10
const GRID_SIZE = 100
const MIN_WORDS = 25
const CHUNK = 160

# Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
# Returns {state, value} with value in 0..n-1.
def rnd [state: int, n: int] {
    let s = (($state * 1664525 + 1013904223) | bits and 0xFFFFFFFF)
    { state: $s, value: (($s // 256) mod $n) }
}

# Fisher-Yates shuffle of a list of chunks (each CHUNK long, except the last).
def shuffle [chunks: list<list<string>>, total: int, state: int] {
    mut a = $chunks
    mut s = $state
    mut i = $total - 1
    while $i > 0 {
        let r = (rnd $s ($i + 1))
        $s = $r.state
        let j = $r.value
        let ci = $i // $CHUNK
        let cj = $j // $CHUNK
        let oi = $i mod $CHUNK
        let oj = $j mod $CHUNK
        let vi = ($a | get $ci | get $oi)
        let vj = ($a | get $cj | get $oj)
        $a = ($a | update $ci ($a | get $ci | update $oi $vj))
        $a = ($a | update $cj ($a | get $cj | update $oj $vi))
        $i = $i - 1
    }
    { chunks: $a, state: $s }
}

# Valid start positions (ascending) for each word length (index len) and direction: bounds test of the Python code.
def valid_table [] {
    0..10 | each { |len|
        0..7 | each { |d|
            let dc = ($DIRS | get $d | get 0)
            let dr = ($DIRS | get $d | get 1)
            0..<$GRID_SIZE | where { |pos|
                let r = $pos // $N
                let c = $pos mod $N
                not (($dc == 1 and ($len + $c) > $N) or ($dc == -1 and ($len - 1) > $c) or ($dr == 1 and ($len + $r) > $N) or ($dr == -1 and ($len - 1) > $r))
            }
        }
    }
}

# Check the cells and, when the word fits, place it. Returns {grid, placed, sol}.
def try_location [grid: list<string>, word: string, chars: list<string>, d: int, pos: int] {
    let len = ($chars | length)
    let dc = ($DIRS | get $d | get 0)
    let dr = ($DIRS | get $d | get 1)
    let step = $dr * $N + $dc

    # check cells
    mut idx = $pos
    for i in 0..<$len {
        let cell = ($grid | get $idx)
        if $cell != " " and $cell != ($chars | get $i) {
            return { grid: $grid, placed: 0, sol: "" }
        }
        $idx = $idx + $step
    }

    # place
    mut g = $grid
    $idx = $pos
    mut overlaps = 0
    for i in 0..<$len {
        if ($g | get $idx) == ($chars | get $i) {
            $overlaps = $overlaps + 1
        } else {
            $g = ($g | update $idx ($chars | get $i))
        }
        if $i < ($len - 1) {
            $idx = $idx + $step
        }
    }

    let placed = $len - $overlaps
    let end = $pos + ($len - 1) * $step
    let c = $pos mod $N
    let r = $pos // $N
    let cc = $c + ($len - 1) * $dc
    let rr = $r + ($len - 1) * $dr
    let sol = if $placed > 0 { $"($word | fill -a left -w 10) \(($c),($r)\)\(($cc),($rr)\)" } else { "" }
    { grid: $g, placed: $placed, sol: $sol }
}

def try_place_word [grid: list<string>, word: string, state: int, valid: list<list<list<int>>>] {
    let r1 = (rnd $state 8)
    let r2 = (rnd $r1.state $GRID_SIZE)
    let rand_dir = $r1.value
    let rand_pos = $r2.value
    let chars = ($word | split chars)
    let len = ($chars | length)
    let first = ($chars | get 0)
    let last = ($chars | last)
    for d in 0..<8 {
        let dir = ($d + $rand_dir) mod 8
        let dc = ($DIRS | get $dir | get 0)
        let dr = ($DIRS | get $dir | get 1)
        let tail = ($len - 1) * ($dr * $N + $dc)
        let lst = ($valid | get $len | get $dir)
        let nlow = ($lst | where { |p| $p < $rand_pos } | length)
        # positions in the order of the Python loop: rand_pos.. then 0..rand_pos-1
        let order = ($lst | skip $nlow | append ($lst | take $nlow))
        for pos in $order {
            let c0 = ($grid | get $pos)
            if $c0 != " " and $c0 != $first { continue }
            let c1 = ($grid | get ($pos + $tail))
            if $c1 != " " and $c1 != $last { continue }
            let res = (try_location $grid $word $chars $dir $pos)
            if $res.placed > 0 {
                return { grid: $res.grid, placed: $res.placed, sol: $res.sol, state: $r2.state }
            }
        }
    }
    { grid: $grid, placed: 0, sol: "", state: $r2.state }
}

def main [] {
    let words0 = (open --raw rsc/unixdict.txt | lines | each { |l| $l | str trim | str lowercase } | where { |s| $s =~ '^[a-z]{3,10}$' })
    let total = ($words0 | length)
    let msg = ("Rosetta Code" | str uppercase | split chars | where { |ch| $ch =~ '^[A-Z]$' })
    let msg_len = ($msg | length)
    let gap = $GRID_SIZE // $msg_len
    let target = $GRID_SIZE - $msg_len
    let valid = (valid_table)

    mut state = 12345
    mut chunks = ($words0 | chunks $CHUNK)
    mut final_grid = []
    mut final_sols = []
    mut attempts = 0
    mut attempt = 0
    while $attempt < 100 and $attempts == 0 {
        $attempt = $attempt + 1
        let sh = (shuffle $chunks $total $state)
        $chunks = $sh.chunks
        $state = $sh.state
        mut grid = (0..<$GRID_SIZE | each { " " })
        for i in 0..<$msg_len {
            let r = (rnd $state ($gap + 1))
            $state = $r.state
            let pos = $i * $gap + $r.value
            $grid = ($grid | update $pos ($msg | get $i))
        }
        mut sols = []
        mut filled = 0
        for word in ($chunks | flatten) {
            let res = (try_place_word $grid $word $state $valid)
            $grid = $res.grid
            $state = $res.state
            $filled = $filled + $res.placed
            if $res.placed > 0 { $sols = ($sols | append $res.sol) }
            if $filled == $target {
                if ($sols | length) >= $MIN_WORDS {
                    $attempts = $attempt
                    $final_grid = $grid
                    $final_sols = $sols
                }
                break
            }
        }
    }

    if $attempts == 0 {
        print "No grid to display"
        return
    }
    let size = ($final_sols | length)
    print $"Attempts: ($attempts)"
    print $"Number of words: ($size)"
    print "\n     0  1  2  3  4  5  6  7  8  9\n"
    let fg = $final_grid
    for r in 0..<$N {
        let row = (0..<$N | each { |c| $" ($fg | get ($r * $N + $c)) " } | str join "")
        print $"($r)   ($row)"
    }
    print ""
    let fs = $final_sols
    for i in (0..<$size | where { |k| $k mod 2 == 0 }) {
        if ($i + 1) < $size {
            print $"($fs | get $i)   ($fs | get ($i + 1))"
        } else {
            print ($fs | get $i)
        }
    }
}
