# Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def dot(a: List[Float64], b: List[Float64]) -> Float64:
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def line_plane_collision(
    plane_normal: List[Float64],
    plane_point: List[Float64],
    ray_direction: List[Float64],
    ray_point: List[Float64],
) raises -> List[Float64]:
    var epsilon = 1e-6
    var ndotu = dot(plane_normal, ray_direction)
    if abs(ndotu) < epsilon:
        raise Error("no intersection or line is within plane")

    var w: List[Float64] = [
        ray_point[0] - plane_point[0],
        ray_point[1] - plane_point[1],
        ray_point[2] - plane_point[2],
    ]
    var si = -dot(plane_normal, w) / ndotu
    var psi: List[Float64] = []
    for i in range(3):
        psi.append(w[i] + si * ray_direction[i] + plane_point[i])
    return psi^


# String(Float64) is the shortest form with ".0" on a whole number, like Python's repr; -0.0 is shown as 0.0
def fmt(x: Float64) -> String:
    if x == 0.0:
        return "0.0"
    return String(x)


def main() raises:
    # Define plane
    var plane_normal: List[Float64] = [0.0, 0.0, 1.0]
    var plane_point: List[Float64] = [0.0, 0.0, 5.0]  # Any point on the plane

    # Define ray
    var ray_direction: List[Float64] = [0.0, -1.0, -1.0]
    var ray_point: List[Float64] = [0.0, 0.0, 10.0]  # Any point along the ray

    var psi = line_plane_collision(plane_normal, plane_point, ray_direction, ray_point)
    print("intersection at [" + fmt(psi[0]) + ", " + fmt(psi[1]) + ", " + fmt(psi[2]) + "]")
