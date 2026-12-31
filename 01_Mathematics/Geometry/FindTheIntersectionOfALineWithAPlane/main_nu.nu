# Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

def dot [a: list<float>, b: list<float>] {
    ($a.0 * $b.0) + ($a.1 * $b.1) + ($a.2 * $b.2)
}

def line_plane_collision [plane_normal: list<float>, plane_point: list<float>, ray_direction: list<float>, ray_point: list<float>] {
    let epsilon = 1e-6
    let ndotu = (dot $plane_normal $ray_direction)
    if ($ndotu | math abs) < $epsilon {
        error make {msg: "no intersection or line is within plane"}
    }

    let w = (0..2 | each {|i| ($ray_point | get $i) - ($plane_point | get $i) })
    let si = (0.0 - (dot $plane_normal $w)) / $ndotu
    0..2 | each {|i| ($w | get $i) + $si * ($ray_direction | get $i) + ($plane_point | get $i) }
}

# the result is whole, so one decimal prints it like Python's repr ("5.0"); adding 0.0 turns -0.0 into 0.0
def fmt [x: float] {
    $x + 0.0 | into string --decimals 1
}

# Define plane
let plane_normal = [0.0 0.0 1.0]
let plane_point = [0.0 0.0 5.0] # Any point on the plane

# Define ray
let ray_direction = [0.0 -1.0 -1.0]
let ray_point = [0.0 0.0 10.0] # Any point along the ray

let psi = (line_plane_collision $plane_normal $plane_point $ray_direction $ray_point)
print $"intersection at [($psi | each {|x| fmt $x } | str join ', ')]"
