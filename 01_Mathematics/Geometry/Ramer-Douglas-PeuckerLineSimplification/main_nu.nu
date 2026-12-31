# Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def perpendicular-distance [point: list<float>, start: list<float>, end: list<float>] {
    let dx = $end.0 - $start.0
    let dy = $end.1 - $start.1
    let mag = ($dx * $dx + $dy * $dy) | math sqrt
    if $mag > 0 {
        ((($point.1 - $start.1) * $dx - ($point.0 - $start.0) * $dy) | math abs) / $mag
    } else {
        0.0
    }
}

# Returns the indices of the points kept between start and end.
def simplify-dp [coords: list<list<float>>, start: int, end: int, tolerance: float] {
    mut max_distance = 0.0
    mut index = 0
    for i in (($start + 1)..<$end) {
        let d = (perpendicular-distance ($coords | get $i) ($coords | get $start) ($coords | get $end))
        if $d > $max_distance {
            $max_distance = $d
            $index = $i
        }
    }
    if $max_distance > $tolerance {
        let r1 = (simplify-dp $coords $start $index $tolerance)
        let r2 = (simplify-dp $coords $index $end $tolerance)
        # combine, removing the duplicate middle point
        ($r1 | drop 1) ++ $r2
    } else {
        [$start $end]
    }
}

# Whole numbers print without ".0", like main_py.py's json.dumps.
def fmt [v: float] {
    if ($v | math floor) == $v { $v | into int | into string } else { $v | into string }
}

let coords: list<list<float>> = [
    [0.0 0.0] [1.0 0.1] [2.0 -0.1] [3.0 5.0] [4.0 6.0]
    [5.0 7.0] [6.0 8.1] [7.0 9.0] [8.0 9.0] [9.0 9.0]
]
let kept = (simplify-dp $coords 0 (($coords | length) - 1) 1.0)
let parts = ($kept | each {|i| let p = ($coords | get $i); $"[(fmt $p.0), (fmt $p.1)]" })
print $"LineString [($parts | str join ', ')]"
