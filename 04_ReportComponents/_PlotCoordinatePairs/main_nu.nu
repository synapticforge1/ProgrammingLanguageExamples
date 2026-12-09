# Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def plot [path: string, x: list<int>, y10: list<int>] {
    mut lines = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">'
        '<rect width="400" height="300" fill="white"/>'
        '<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>'
        '<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>'
    ]
    for xi in $x {
        let px = 40 + 36 * $xi
        $lines = ($lines | append $'<text x="($px)" y="276" font-size="11" text-anchor="middle">($xi)</text>')
    }
    for v in [0 50 100 150 200] {
        let ty = 260 - ($v * 12 // 10) + 4
        $lines = ($lines | append $'<text x="34" y="($ty)" font-size="11" text-anchor="end">($v)</text>')
    }
    let pts = (0..<($x | length) | each {|i|
        let a = 40 + 36 * ($x | get $i)
        let b = 260 - ((($y10 | get $i) * 12 + 50) // 100)
        $"($a),($b)"
    })
    let pstr = ($pts | str join ' ')
    $lines = ($lines | append $'<polyline fill="none" stroke="blue" points="($pstr)"/>')
    for i in 0..<($x | length) {
        let a = 40 + 36 * ($x | get $i)
        let b = 260 - ((($y10 | get $i) * 12 + 50) // 100)
        $lines = ($lines | append $'<circle cx="($a)" cy="($b)" r="3" fill="red"/>')
    }
    $lines = ($lines | append '</svg>')
    (($lines | str join (char lf)) + (char lf)) | save -f $path
}

let x = [0 1 2 3 4 5 6 7 8 9]
# y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
let y10 = [27 28 314 381 580 762 1005 1300 1493 1800]
plot plot.svg $x $y10
print $"Wrote plot.svg with ($x | length) points"
