# Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
# Transliterated from main_kt.kt (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# As in main_kt.kt, one pass over the steps adds up all five rules. The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).

def integrate [name: string, a: float, b: float, n: int, f: closure] {
    let h = ($b - $a) / $n
    mut left = 0.0
    mut mid = 0.0
    mut right = 0.0
    mut trap = 0.0
    mut simp = 0.0
    for i in 0..<$n {
        let x = $a + $i * $h
        let fl = (do $f $x)
        let fm = (do $f ($x + $h / 2.0))
        let fr = (do $f ($x + $h))
        $left += $fl
        $mid += $fm
        $right += $fr
        $trap += ($fl + $fr) / 2.0
        $simp += ($fl + 4.0 * $fm + $fr) / 6.0
    }
    let results = [[rule sum]; [leftRect $left] [midRect $mid] [rightRect $right] [trapezium $trap] [simpson $simp]]
    let from = ($a | into string --decimals 1)
    let to = ($b | into string --decimals 1)
    for note in ["steps" "steps and fractions"] {
        for r in $results {
            print $"($name) integrated using ($r.rule)"
            print $"  from ($from) to ($to) \(($n) ($note)\) = ($r.sum * $h | into string --decimals 7)"
        }
    }
}

integrate cube 0.0 1.0 100 {|x| $x * $x * $x }
integrate reciprocal 1.0 100.0 1000 {|x| 1.0 / $x }
integrate identity 0.0 5000.0 5000000 {|x| $x }
integrate identity 0.0 6000.0 6000000 {|x| $x }
