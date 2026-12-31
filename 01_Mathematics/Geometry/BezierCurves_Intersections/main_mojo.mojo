# Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
# Mojo has no format spec ({:.6f} fails), so fixed6 prints six decimals by hand (the values are far from a rounding tie).


@fieldwise_init
struct Spline(Copyable, Movable):
    var c0: Float64
    var c1: Float64
    var c2: Float64


@fieldwise_init
struct Curve(Copyable, Movable):
    var x: Spline
    var y: Spline


struct Found(Copyable, Movable):
    var xs: List[Float64]
    var ys: List[Float64]

    def __init__(out self):
        self.xs = List[Float64]()
        self.ys = List[Float64]()


def absf(v: Float64) -> Float64:
    if v < 0.0:
        return -v
    return v


def bernstein_to_spower(b0: Float64, b1: Float64, b2: Float64) -> Spline:
    return Spline(b0, (2.0 * b1) - b0 - b2, b2)


def spline_portion(s: Spline, t0: Float64, t1: Float64) -> Spline:
    var t0_t0 = t0 * t0
    var t0_t1 = t0 * t1
    var t1_t1 = t1 * t1
    var c2p1m0 = s.c2 + s.c1 - s.c0
    return Spline(
        s.c0 + (c2p1m0 * t0) - (s.c1 * t0_t0),
        (s.c1 * t1_t1) - (2.0 * s.c1 * t0_t1) + (s.c1 * t0_t0),
        s.c0 + (c2p1m0 * t1) - (s.c1 * t1_t1),
    )


def curve_portion(c: Curve, t0: Float64, t1: Float64) -> Curve:
    return Curve(spline_portion(c.x, t0, t1), spline_portion(c.y, t0, t1))


def flat_enough(c: Curve, tol: Float64) -> Bool:
    var dx = c.x.c2 - c.x.c0
    var dy = c.y.c2 - c.y.c0
    var error_squared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1))
    var length_squared = (dx * dx) + (dy * dy)
    return error_squared <= length_squared * tol * tol


# Returns True and sets x, y when the segments intersect.
def test_line_segment_intersection(
    ax0: Float64, ax1: Float64, ay0: Float64, ay1: Float64,
    bx0: Float64, bx1: Float64, by0: Float64, by1: Float64,
    mut x: Float64, mut y: Float64,
) -> Bool:
    var anumer = (bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0
    var bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
    var denom = (ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0)
    var ta = anumer / denom
    var tb = bnumer / denom
    if 0.0 <= ta and ta <= 1.0 and 0.0 <= tb and tb <= 1.0:
        x = ((1.0 - ta) * ax0) + (ta * ax1)
        y = ((1.0 - ta) * ay0) + (ta * ay1)
        return True
    return False


def too_close(x: Float64, y: Float64, f: Found, spacing: Float64) -> Bool:
    for i in range(len(f.xs)):
        if absf(x - f.xs[i]) < spacing and absf(y - f.ys[i]) < spacing:
            return True
    return False


def recursion(
    tp0: Float64, tp1: Float64, tq0: Float64, tq1: Float64,
    P: Curve, Q: Curve, tol: Float64, spacing: Float64,
    max_points: Int, mut f: Found,
):
    if len(f.xs) == max_points:
        return
    elif not flat_enough(curve_portion(P, tp0, tp1), tol):
        var tp_half = (0.5 * tp0) + (0.5 * tp1)
        if not flat_enough(curve_portion(Q, tq0, tq1), tol):
            var tq_half = (0.5 * tq0) + (0.5 * tq1)
            recursion(tp0, tp_half, tq0, tq_half, P, Q, tol, spacing, max_points, f)
            recursion(tp0, tp_half, tq_half, tq1, P, Q, tol, spacing, max_points, f)
            recursion(tp_half, tp1, tq0, tq_half, P, Q, tol, spacing, max_points, f)
            recursion(tp_half, tp1, tq_half, tq1, P, Q, tol, spacing, max_points, f)
        else:
            recursion(tp0, tp_half, tq0, tq1, P, Q, tol, spacing, max_points, f)
            recursion(tp_half, tp1, tq0, tq1, P, Q, tol, spacing, max_points, f)
    elif not flat_enough(curve_portion(Q, tq0, tq1), tol):
        var tq_half = (0.5 * tq0) + (0.5 * tq1)
        recursion(tp0, tp1, tq0, tq_half, P, Q, tol, spacing, max_points, f)
        recursion(tp0, tp1, tq_half, tq1, P, Q, tol, spacing, max_points, f)
    else:
        var p1 = curve_portion(P, tp0, tp1)
        var q1 = curve_portion(Q, tq0, tq1)
        var x: Float64 = 0.0
        var y: Float64 = 0.0
        if test_line_segment_intersection(
            p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2,
            q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2, x, y,
        ) and not too_close(x, y, f, spacing):
            f.xs.append(x)
            f.ys.append(y)


def fixed6(v: Float64) -> String:
    var a = absf(v)
    var n = Int(a * 1000000.0 + 0.5)
    var whole = n // 1000000
    var frac = String(n % 1000000)
    while frac.byte_length() < 6:
        frac = "0" + frac
    var sign = "-" if v < 0.0 and n != 0 else ""
    return sign + String(whole) + "." + frac


def main():
    var P = Curve(bernstein_to_spower(-1.0, 0.0, 1.0), bernstein_to_spower(0.0, 10.0, 0.0))
    var Q = Curve(bernstein_to_spower(2.0, -8.0, 2.0), bernstein_to_spower(1.0, 2.0, 3.0))
    var flatness_tolerance = 0.001
    var point_spacing = 0.000001  # max norm minimum spacing
    var max_points = 10
    var f = Found()
    recursion(0.0, 1.0, 0.0, 1.0, P, Q, flatness_tolerance, point_spacing, max_points, f)
    for i in range(len(f.xs)):
        print("(" + fixed6(f.xs[i]) + ", " + fixed6(f.ys[i]) + ")")
