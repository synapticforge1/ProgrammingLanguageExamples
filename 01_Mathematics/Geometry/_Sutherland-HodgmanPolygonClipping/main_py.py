#! uv run --python 3.13
# /// script
# dependencies = [
#     "slint",
# ]
# ///

import slint
from pathlib import Path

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

def to_svg_path(points):
    if not points: return ""
    return f"M {points[0][0]} {points[0][1]} " + " ".join(f"L {p[0]} {p[1]}" for p in points[1:]) + " Z"

def main():
    sh = SutherlandHodgman()
    metrics = sh.get_metrics()
    
    # Load the common .slint file
    ui_path = Path(__file__).parent / "rsc" / "app.slint"
    ui = slint.load_file(str(ui_path))
    window = ui.AppWindow()
    
    window.win_width = metrics['width']
    window.win_height = metrics['height']
    window.subject_path = to_svg_path(sh.subject)
    window.clipper_path = to_svg_path(sh.clipper)
    window.result_path = to_svg_path(sh.result)
    
    window.run()

if __name__ == "__main__":
    main()