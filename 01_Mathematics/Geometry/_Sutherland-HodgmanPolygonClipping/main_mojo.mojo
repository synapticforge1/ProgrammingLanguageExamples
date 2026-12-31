# Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale by a
# power of ten (built by repeated multiplication, which is exact) so 14 digits stay before the point, round half even,
# scale back; String(Float64) then gives the shortest form with ".0" on a whole number, like Python's repr.


struct Pt(Copyable, Movable):
    var x: Float64
    var y: Float64

    def __init__(out self, x: Float64, y: Float64):
        self.x = x
        self.y = y


def is_inside(a: Pt, b: Pt, c: Pt) -> Bool:
    return (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x)


def get_intersection(a: Pt, b: Pt, p: Pt, q: Pt) -> Pt:
    var a1 = b.y - a.y
    var b1 = a.x - b.x
    var c1 = a1 * a.x + b1 * a.y
    var a2 = q.y - p.y
    var b2 = p.x - q.x
    var c2 = a2 * p.x + b2 * p.y
    var d = a1 * b2 - a2 * b1
    return Pt((b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d)


def clip_polygon(subject: List[Pt], clipper: List[Pt]) -> List[Pt]:
    var result = subject.copy()
    var len_clipper = len(clipper)
    for i in range(len_clipper):
        var input_list = result.copy()
        result = List[Pt]()
        var len_input = len(input_list)
        var a = clipper[(i + len_clipper - 1) % len_clipper].copy()
        var b = clipper[i].copy()
        for j in range(len_input):
            var p = input_list[(j + len_input - 1) % len_input].copy()
            var q = input_list[j].copy()
            if is_inside(a, b, q):
                if not is_inside(a, b, p):
                    result.append(get_intersection(a, b, p, q))
                result.append(q.copy())
            elif is_inside(a, b, p):
                result.append(get_intersection(a, b, p, q))
    return result^


def round14(x: Float64) -> Float64:
    var a = x if x > 0.0 else -x
    var s: Float64 = 1.0
    while a * s < 1.0e13:
        s = s * 10.0
    while a * s >= 1.0e14:
        s = s / 10.0
    var v = a * s
    var n = Float64(Int(v))
    var d = v - n
    if d > 0.5 or (d == 0.5 and Int(n) % 2 == 1):
        n = n + 1.0
    var out = n / s
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    return String(round14(x))


# hundredths as an integer, so every language writes the same text: 116.67
def num2(n: Int) -> String:
    var r = n % 100
    if r < 10:
        return "0" + String(r)
    return String(r)


def svg_path(pts: List[Pt]) -> String:
    var out = String()
    for i in range(len(pts)):
        var x = Int(pts[i].x * 100.0 + 0.5)
        var y = Int(pts[i].y * 100.0 + 0.5)
        out += ("M " if i == 0 else "L ") + String(x // 100) + "." + num2(x) + " " + String(y // 100) + "." + num2(y) + " "
    return out + "Z"


def main() raises:
    var subject: List[Pt] = [
        Pt(50.0, 150.0), Pt(200.0, 50.0), Pt(350.0, 150.0), Pt(350.0, 300.0), Pt(250.0, 300.0),
        Pt(200.0, 250.0), Pt(150.0, 350.0), Pt(100.0, 250.0), Pt(100.0, 200.0),
    ]
    var clipper: List[Pt] = [Pt(100.0, 100.0), Pt(300.0, 100.0), Pt(300.0, 300.0), Pt(100.0, 300.0)]
    var result = clip_polygon(subject, clipper)

    print("Clipped polygon:")
    for i in range(len(result)):
        print("(" + fmt(result[i].x) + ", " + fmt(result[i].y) + ")")

    var lines = List[String]()
    lines.append('<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 400 400">')
    lines.append('<rect width="400" height="400" fill="white"/>')
    lines.append('<path d="' + svg_path(subject) + '" fill="none" stroke="blue" stroke-width="2"/>')
    lines.append('<path d="' + svg_path(clipper) + '" fill="none" stroke="red" stroke-width="2"/>')
    lines.append('<path d="' + svg_path(result) + '" fill="green" fill-opacity="0.4" stroke="green" stroke-width="1"/>')
    lines.append("</svg>")
    var out = String()
    for i in range(len(lines)):
        out += lines[i] + "\n"
    with open("plot.svg", "w") as f:
        f.write(out)
    print("Wrote plot.svg")
