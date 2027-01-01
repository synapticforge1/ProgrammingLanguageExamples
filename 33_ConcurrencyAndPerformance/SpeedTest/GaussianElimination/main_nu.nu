# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
# The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
# best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
# The results go to stdout, the times to stderr.

# n rows of n + 1 whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
def equations [n: int] {
    1..($n * $n)
    | generate {|_, seed = 1|
        let next = $seed * 48271 mod 2147483647
        {out: ($next mod 2001 - 1000.0), next: $next}
    }
    | chunks $n
    | each {|row| [...$row ($row | enumerate | each {|r| $r.item * ($r.index mod 10 + 1) } | math sum)] }
}

# The place of the row that starts with the largest number. Using that row keeps rounding errors small.
def largest []: list<list<float>> -> int {
    $in | each {|row| $row.0 | math abs } | enumerate | reduce {|a, b| if $a.item > $b.item { $a } else { $b } } | get index
}

# Finds the answers from the last one to the first. Row i holds the numbers from column i on, and the right-hand side.
def answers []: list<list<float>> -> list<float> {
    $in | reverse | reduce --fold [] {|row, known|
        let sum = $row | skip 1 | zip $known | reduce --fold 0.0 {|p, sum| $sum + $p.0 * $p.1 }
        [((($row | last) - $sum) / $row.0) ...$known]
    }
}

# Clears one column at a time. Each row loses its first number in every step.
def row-by-row []: list<list<float>> -> list<list<float>> {
    mut rows = $in
    mut done = []
    while ($rows | is-not-empty) {
        let best = $rows | largest
        let top = $rows | get $best
        let pivot = $top.0
        let rest = $top | skip 1
        $rows = $rows | drop nth $best | each {|row|
            let factor = $row.0 / $pivot
            $row | skip 1 | zip $rest | each {|p| $p.0 - $factor * $p.1 }
        }
        $done = $done | append [$top]
    }
    $done
}

# Clears eight columns at a time. Going through a row costs much more than the arithmetic, so this goes through it once for eight
# columns. Each row is kept as its next eight numbers (head), the rest of them (tail), and the factors found so far.
def eight-columns []: list<list<float>> -> list<list<float>> {
    mut rows = $in
    mut done = []
    while ($rows | length) > 8 {
        # Clear the eight columns by themselves.
        mut parts = $rows | each {|row| {head: ($row | take 8), tail: ($row | skip 8), factors: []} }
        mut tops = []
        for _ in 1..8 {
            let best = $parts | get head | largest
            let top = $parts | get $best
            let pivot = $top.head.0
            let rest = $top.head | skip 1
            # Bring the rest of this row up to date with the rows above it.
            let tail = $tops | zip $top.factors | reduce --fold $top.tail {|t, tail|
                let factor = $t.1
                $tail | zip $t.0.tail | each {|p| $p.0 - $factor * $p.1 }
            }
            $tops = $tops | append {head: $top.head, tail: $tail}
            $parts = $parts | drop nth $best | each {|part|
                let factor = $part.head.0 / $pivot
                {
                    head: ($part.head | skip 1 | zip $rest | each {|p| $p.0 - $factor * $p.1 })
                    tail: $part.tail
                    factors: [...$part.factors $factor]
                }
            }
        }
        $done = $done | append ($tops | each {|top| [[...$top.head ...$top.tail]] } | flatten)
        # Subtract all eight rows from each row below. `columns` holds the eight numbers of every column.
        let tails = $tops | get tail
        let columns = $tails.0 | zip $tails.1 | zip ($tails.2 | zip $tails.3) | zip ($tails.4 | zip $tails.5 | zip ($tails.6 | zip $tails.7))
            | each {|c| [...$c.0.0 ...$c.0.1 ...$c.1.0 ...$c.1.1] }
        $rows = $parts | each {|part|
            let f = $part.factors
            let f0 = $f.0; let f1 = $f.1; let f2 = $f.2; let f3 = $f.3
            let f4 = $f.4; let f5 = $f.5; let f6 = $f.6; let f7 = $f.7
            $part.tail | zip $columns | each {|p|
                let t = $p.1
                $p.0 - $f0 * $t.0 - $f1 * $t.1 - $f2 * $t.2 - $f3 * $t.3 - $f4 * $t.4 - $f5 * $t.5 - $f6 * $t.6 - $f7 * $t.7
            }
        }
    }
    $done | append ($rows | row-by-row)
}

def report [name: string, n: int, eliminate: closure] {
    let rows = equations $n
    let start = date now
    let x = $rows | do $eliminate | answers
    let ms = ((date now) - $start) / 1ms
    let worst = $x | enumerate | each {|a| $a.item - ($a.index mod 10 + 1) | math abs } | math max
    # Nu takes floats that are this close for equal, so they are scaled up first.
    let verdict = if $worst * 1e9 < 1 { "below" } else { "NOT below" }
    let total = $x | reduce {|answer, sum| $sum + $answer } | into string --decimals 6
    print $"($name), ($n) equations: sum of the answers = ($total), largest error ($verdict) 0.000000001"
    print --stderr $"($name), ($n) equations: ($ms) ms"
}

report "Row by row" 500 { row-by-row }
report "Fastest form" 500 { eight-columns }
