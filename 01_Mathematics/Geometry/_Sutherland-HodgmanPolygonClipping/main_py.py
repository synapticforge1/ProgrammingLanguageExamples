#! uv run --python 3.13
# Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D16): prints the clipped polygon's vertices (each value rounded to 14 significant digits, D74) and writes plot.svg (subject blue, clip polygon red, result green) instead of opening a slint window.

class SutherlandHodgman:
    def __init__(self):
        self.subject = [[50, 150], [200, 50], [350, 150], [350, 300], [250, 300], [200, 250], [150, 350], [100, 250], [100, 200]]
        self.clipper = [[100, 100], [300, 100], [300, 300], [100, 300]]
        self.result = []
        self.clip_polygon()

    def clip_polygon(self):
        self.result = list(self.subject)
        len_clipper = len(self.clipper)
        for i in range(len_clipper):
            input_list = self.result
            self.result = []
            len_input = len(input_list)
            a = self.clipper[(i + len_clipper - 1) % len_clipper]
            b = self.clipper[i]
            for j in range(len_input):
                p = input_list[(j + len_input - 1) % len_input]
                q = input_list[j]
                if self.is_inside(a, b, q):
                    if not self.is_inside(a, b, p):
                        self.result.append(self.get_intersection(a, b, p, q))
                    self.result.append(q)
                elif self.is_inside(a, b, p):
                    self.result.append(self.get_intersection(a, b, p, q))

    def is_inside(self, a, b, c):
        return (b[0] - a[0]) * (c[1] - a[1]) > (b[1] - a[1]) * (c[0] - a[0])

    def get_intersection(self, a, b, p, q):
        a1, b1 = b[1] - a[1], a[0] - b[0]
        c1 = a1 * a[0] + b1 * a[1]
        a2, b2 = q[1] - p[1], p[0] - q[0]
        c2 = a2 * p[0] + b2 * p[1]
        d = a1 * b2 - a2 * b1
        return [(b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d]

    def get_metrics(self):
        all_pts = self.subject + self.clipper
        min_x = min(p[0] for p in all_pts)
        max_x = max(p[0] for p in all_pts)
        min_y = min(p[1] for p in all_pts)
        max_y = max(p[1] for p in all_pts)

        width = max_x - min_x + 100
        height = max_y - min_y + 100
        
        return {
            "width": width,
            "height": height,
            "centerX": (min_x + max_x) / 2,
            "centerY": (min_y + max_y) / 2
        }

# 14 significant digits (D74), shortest form with ".0" on whole numbers: Python's repr
def fmt(x):
    return repr(float(f"{x:.14g}"))

# hundredths as an integer, so every language writes the same text: 116.67
def svg_num(x):
    n = int(x * 100 + 0.5)
    return f"{n // 100}.{n % 100:02d}"

def to_svg_path(points):
    if not points: return ""
    return f"M {svg_num(points[0][0])} {svg_num(points[0][1])} " + " ".join(f"L {svg_num(p[0])} {svg_num(p[1])}" for p in points[1:]) + " Z"

def main():
    sh = SutherlandHodgman()
    metrics = sh.get_metrics()

    print("Clipped polygon:")
    for p in sh.result:
        print(f"({fmt(p[0])}, {fmt(p[1])})")

    w, h = metrics["width"], metrics["height"]
    lines = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
        f'<rect width="{w}" height="{h}" fill="white"/>',
        f'<path d="{to_svg_path(sh.subject)}" fill="none" stroke="blue" stroke-width="2"/>',
        f'<path d="{to_svg_path(sh.clipper)}" fill="none" stroke="red" stroke-width="2"/>',
        f'<path d="{to_svg_path(sh.result)}" fill="green" fill-opacity="0.4" stroke="green" stroke-width="1"/>',
        '</svg>',
    ]
    with open("plot.svg", "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("Wrote plot.svg")

if __name__ == "__main__":
    main()
