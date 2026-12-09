# Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
# Transliterated from main_rs.rs (Rosetta Code has no Nu solution in this format). Task text: GFDL 1.3. See ATTRIBUTION.md.
let scores = [[44 Solomon] [42 Jason] [42 Errol] [41 Garry] [41 Bernard] [41 Barry] [39 Stephen]]
let n = ($scores | length)
let names = [scRank mcRank dRank oRank fRank]
print "\nScores to be ranked (best first):"
for e in $scores { print $"        ($e.0) ($e.1)" }
for m in 0..4 {
    print $"\n($names | get $m):"
    mut dense = 0
    for i in 0..<$n {
        mut lo = $i
        mut hi = $i
        let s = ($scores | get $i | get 0)
        while $lo > 0 and ($scores | get ($lo - 1) | get 0) == $s { $lo -= 1 }
        while $hi < ($n - 1) and ($scores | get ($hi + 1) | get 0) == $s { $hi += 1 }
        if $i == $lo { $dense += 1 }
        let rank = if $m == 4 {
            let twice = $lo + $hi + 2
            let frac = if ($twice mod 2) == 1 { "5" } else { "0" }
            $"(($twice // 2)).($frac)"
        } else {
            let r = ([($lo + 1) ($hi + 1) $dense ($i + 1)] | get $m)
            $r | into string | fill -a right -w 3
        }
        print $"  ($rank), [($s), '($scores | get $i | get 1)']"
    }
}
