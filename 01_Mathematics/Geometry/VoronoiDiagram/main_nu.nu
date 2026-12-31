# Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
const W = 60
const H = 60
const N = 12

# Draw x, y, r, g, b for each site from the minstd generator.
mut state = 1
mut vals = []
for _ in 0..<($N * 5) {
    $state = ($state * 48271) mod 2147483647
    $vals = ($vals | append $state)
}
let drawn = $vals
let sites = (0..<$N | each {|i|
    let b = $i * 5
    {
        x: (($drawn | get $b) mod $W)
        y: (($drawn | get ($b + 1)) mod $H)
        r: (($drawn | get ($b + 2)) mod 256)
        g: (($drawn | get ($b + 3)) mod 256)
        b: (($drawn | get ($b + 4)) mod 256)
    }
})

let rows = (0..<$H | each {|y|
    0..<$W | each {|x|
        mut best = 0
        mut dmin = (($sites | get 0 | get x) - $x) ** 2 + (($sites | get 0 | get y) - $y) ** 2
        for i in 1..<$N {
            let s = ($sites | get $i)
            let d = ($s.x - $x) ** 2 + ($s.y - $y) ** 2
            if $d < $dmin {
                $dmin = $d
                $best = $i
            }
        }
        let c = ($sites | get $best)
        $"($c.r) ($c.g) ($c.b)"
    } | str join " "
})
let text = (["P3" $"($W) ($H)" "255"] | append $rows | str join (char lf))
($text + (char lf)) | save -f voronoi.ppm
print $"Wrote voronoi.ppm with ($N) sites"
