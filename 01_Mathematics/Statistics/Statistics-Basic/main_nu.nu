# Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
def sd1 [numbers: list<float>] {
    if ($numbers | is-empty) { return [0.0 0.0] }
    let count = ($numbers | length)
    let mean = ($numbers | math sum) / $count
    let sd = (($numbers | each {|n| ($n - $mean) * ($n - $mean) } | math sum) / $count | math sqrt)
    [$sd $mean]
}

def sd2 [numbers: list<float>] {
    if ($numbers | is-empty) { return [0.0 0.0] }
    mut sx = 0.0
    mut sxx = 0.0
    mut n = 0
    for x in $numbers {
        $sx += $x
        $sxx += $x * $x
        $n += 1
    }
    [(($n * $sxx - $sx * $sx | math sqrt) / $n) ($sx / $n)]
}

def histogram [numbers: list<float>] {
    let maxwidth = 50 # characters
    # sorted, the numbers of one bin stand together
    let bins = ($numbers | each {|n| $n * 10 | math floor } | sort | uniq --count)
    let h = (0..9 | each {|b| $bins | where value == $b | get count | append 0 | first })
    let mx = ($h | math max)
    print ""
    for row in ($h | enumerate) {
        let bar = ("" | fill --character "+" --width ($row.item * $maxwidth // $mx))
        print $"($row.index / 10 | into string --decimals 1): ($bar)"
    }
    print ""
}

def fixed6 [x: float] { $x | into string --decimals 6 }

mut state = 1
for i in 1..5 {
    let size = 10 ** $i
    # state holds the last number drawn, so the next size goes on from there
    let start = $state
    let states = (generate {|s| let t = $s * 48271 mod 2147483647; {out: $t, next: $t} } $start | first $size)
    $state = ($states | last)
    let n = ($states | each {|s| $s / 2147483647 })
    print $"\n##\n## ($size) numbers\n##"
    let a = (sd1 $n)
    print $"  Naive  method: sd: (fixed6 $a.0), mean: (fixed6 $a.1)"
    let b = (sd2 $n)
    print $"  Second method: sd: (fixed6 $b.0), mean: (fixed6 $b.1)"
    histogram $n
}
