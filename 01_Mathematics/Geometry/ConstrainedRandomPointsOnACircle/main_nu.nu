# Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
mut points = []
for y in (-15..15) {
    for x in (-15..15) {
        let r2 = $x * $x + $y * $y
        if $r2 >= 100 and $r2 <= 225 {
            $points = ($points | append [[$x $y]])
        }
    }
}

mut cells = (0..<961 | each { 0 })
mut state = 1
for _ in 0..<100 {
    $state = ($state * 48271) mod 2147483647
    let p = ($points | get ($state mod ($points | length)))
    let k = ($p.1 + 15) * 31 + ($p.0 + 15)
    $cells = ($cells | update $k 1)
}

let grid = $cells
let rows = (0..<31 | each {|r|
    0..<31 | each {|c|
        if ($grid | get ($r * 31 + $c)) == 1 { "255 0 255" } else { "0 0 0" }
    } | str join " "
})
let text = (["P3" "31 31" "255"] | append $rows | str join (char lf))
($text + (char lf)) | save -f circle.ppm
print $"Wrote circle.ppm with ($grid | math sum) distinct points"
