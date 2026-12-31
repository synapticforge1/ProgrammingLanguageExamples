# Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a float.
# Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
# Only squared distances are compared, which gives the same nearest mean without a square root.

$env.state = 1

def --env next-state [] {
    $env.state = $env.state * 48271 mod 2147483647
    $env.state
}

def --env rand-float [] {
    (next-state) / 2147483647
}

def --env rand-int [n: int] {
    (next-state) mod $n
}

# Note (Nu 0.118): each call of a `def --env` command takes longer the more environment variables there are (seconds for the
# 720,000 steps needed here), so the 12 steps run on a local copy of the state.
def --env gauss [mean: float, stdv: int] {
    mut s = $env.state
    mut total = 0
    for _ in 1..12 {
        $s = $s * 48271 mod 2147483647
        $total += $s
    }
    $env.state = $s
    $mean + $stdv * ($total / 2147483647 - 6)
}

def to-grid [v: float] {
    ($v * 16 + 0.5 | math floor) / 16.0
}

# The index of the nearest mean and the squared distance to it.
def nearest [x: float, y: float, mean: list] {
    mut i_min = 0
    mut d_min = -1.0
    mut i = 0
    for m in $mean {
        let dx = $x - $m.x
        let dy = $y - $m.y
        let d = $dx * $dx + $dy * $dy
        if $i == 0 or $d < $d_min {
            $d_min = $d
            $i_min = $i
        }
        $i += 1
    }
    {i: $i_min, d: $d_min}
}

def --env kmpp-seeds [k: int, data: list] {
    let first = ($data | get (rand-int ($data | length)))
    mut s = [{x: $first.x, y: $first.y}]
    for _ in 1..<$k {
        let seeds = $s
        let d2 = ($data | each {|p| (nearest $p.x $p.y $seeds).d })
        let target = (rand-float) * ($d2 | math sum)
        mut j = 0
        mut sum = 0.0
        for d in $d2 {
            $sum += $d
            if $sum >= $target { break }
            $j += 1
        }
        let chosen = ($data | get $j)
        $s ++= [{x: $chosen.x, y: $chosen.y}]
    }
    $s
}

# The centroid (0, 0 for an empty cluster) and the number of points of each cluster; c holds each point's cluster.
def centroids [k: int, data: list, c: list] {
    let groups = ($data | zip $c | group-by {|e| $e.1 | into string })
    0..<$k | each {|i|
        let points = ($groups | get --optional ($i | into string) | default [] | each {|e| $e.0 })
        let n = ($points | length)
        if $n == 0 { {x: 0.0, y: 0.0, n: 0} } else {
            {x: (($points.x | math sum) / $n), y: (($points.y | math sum) / $n), n: $n}
        }
    }
}

# Lloyd's algorithm; returns the cluster number of each point.
def k-means [data: list, seeds: list] {
    let k = ($seeds | length)
    mut c = ($data | each {|p| (nearest $p.x $p.y $seeds).i })
    loop {
        let mean = (centroids $k $data $c)
        let c_new = ($data | each {|p| (nearest $p.x $p.y $mean).i })
        if $c_new == $c { break }    # no changes
        $c = $c_new
    }
    $c
}

def --env kmpp [k: int, data: list] {
    k-means $data (kmpp-seeds $k $data)
}

def --env gen-ec-data [ec: record] {
    mut orig = []
    mut data = []
    for i in 0..<$ec.k {
        let x = (rand-float) * $ec.x_box
        let y = (rand-float) * $ec.y_box
        $orig ++= [{x: $x, y: $y}]
        mut points = []
        for _ in 1..($ec.n_points // $ec.k) {
            let px = (to-grid (gauss $x $ec.stdv))
            let py = (to-grid (gauss $y $ec.stdv))
            $points ++= [{x: $px, y: $py, c: $i}]
        }
        $data ++= $points
    }
    {orig: $orig, data: $data}
}

def --env vis [ec: record, data: list, fn: string] {
    mut colors = []
    for _ in 0..<$ec.k { $colors ++= [[(rand-int 10) (rand-int 10) (rand-int 10)]] }
    let colors = $colors
    let width = $ec.x_box + 2 * $ec.stdv
    let height = $ec.y_box + 2 * $ec.stdv

    # `update` copies the whole list to change one element, so the pixels are not set one by one: the background and
    # the points are grouped by pixel number, and the last entry of each group is the pixel's colour.
    let background = (0..<($width * $height) | each {|i| {i: $i, rgb: [9 9 9]} })
    let points = ($data | each {|p|
        let ix = ($p.x | math floor) + $ec.stdv
        let iy = ($ec.y_box - $p.y | math floor) + $ec.stdv
        if $ix >= 0 and $ix < $width and $iy >= 0 and $iy < $height {
            {i: ($iy * $width + $ix), rgb: ($colors | get $p.c)}
        }
    } | compact)
    let pixels = ($background ++ $points | group-by {|e| $e.i | into string } | values | each {|g| ($g | last).rgb })

    let rows = ($pixels | chunks $width | each {|row| $row | flatten | str join " " } | str join "\n")
    $"P3\n($width) ($height)\n9\n($rows)\n" | save --raw --force $fn
    let checksum = ($pixels | flatten | reduce --fold 0 {|v, total| ($total * 31 + $v) mod 1000003 })
    print $"Wrote ($fn): ($width)x($height), checksum ($checksum)"
}

# A number with one decimal, right-aligned.
def fixed1 [v: float, width: int] {
    let tenths = ($v | math abs) * 10 | math round
    let sign = if $v < 0 and $tenths > 0 { "-" } else { "" }
    $"($sign)($tenths // 10).($tenths mod 10)" | fill --alignment right --width $width
}

let ec = {k: 6, n_points: 30000, x_box: 300, y_box: 200, stdv: 30}

let generated = (gen-ec-data $ec)
let data = $generated.data
vis $ec $data "origin.ppm"
print "\nData set origins:"
print "    x      y"
for o in $generated.orig {
    print $"(fixed1 $o.x 5)  (fixed1 $o.y 5)"
}

let c = (kmpp $ec.k $data)

print "\nCluster centroids, mean distance from centroid, number of points:"
print "    x      y  distance  points"
let cent = (centroids $ec.k $data $c)
let clustered = ($data | zip $c | each {|e| {x: $e.0.x, y: $e.0.y, c: $e.1} })
for i in 0..<$ec.k {
    let m = ($cent | get $i)
    let dist = ($clustered | where c == $i | each {|p| (nearest $p.x $p.y [$m]).d | math sqrt } | append 0.0 | math sum)
    let mean_dist = if $m.n == 0 { 0.0 } else { $dist / $m.n }
    print $"(fixed1 $m.x 5)  (fixed1 $m.y 5)  (fixed1 $mean_dist 8)  ($m.n | fill --alignment right --width 6)"
}
print ""
vis $ec $clustered "clusters.ppm"
