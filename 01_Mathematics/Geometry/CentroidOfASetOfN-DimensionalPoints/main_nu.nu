# Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def centroid [pts: list<list<float>>] {
    let n = ($pts | length)
    let d = ($pts | first | length)
    0..<$d | each {|j| ($pts | each {|p| $p | get $j } | math sum) / $n }
}

# a float turns into the shortest round-trip text; ".0" is added to a whole number, like Python's repr
def fmt [x: float] {
    let s = ($x | into string)
    if ($s | str contains ".") { $s } else { $s + ".0" }
}

def braces [v: list<float>] {
    "{" + ($v | each {|x| fmt $x } | str join ", ") + "}"
}

let sets = [
    [[1.0] [2.0] [3.0]]
    [[8.0 2.0] [0.0 0.0]]
    [[5.0 5.0 0.0] [10.0 10.0 0.0]]
    [[1.0 3.1 6.5] [-2.0 -5.0 3.4] [-7.0 -4.0 9.0] [2.0 0.0 3.0]]
    [[0.0 0.0 0.0 0.0 1.0] [0.0 0.0 0.0 1.0 0.0] [0.0 0.0 1.0 0.0 0.0] [0.0 1.0 0.0 0.0 0.0]]
]
for pts in $sets {
    print ("{" + ($pts | each {|p| braces $p } | str join ", ") + "} => Centroid: " + (braces (centroid $pts)))
}
