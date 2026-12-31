# Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D84): writes the 60x60 image as the plain-text PPM voronoi.ppm instead of a 500x500 PIL PNG (no image.show()), and prints a fixed confirmation line.
# Changed (D29): sites and colours come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn in the order x, y, r, g, b per site) instead of random.randrange.
# Changed: distances are squared integers instead of math.hypot, so every language picks the same nearest site (ties go to the lowest site index); the file's mixed tab/space indentation (a TabError) is now spaces.
import os


def generate_voronoi_diagram(width, height, num_cells):
    state = 1

    def next_value(limit):
        nonlocal state
        state = state * 48271 % 2147483647
        return state % limit

    imgx, imgy = width, height
    nx = []
    ny = []
    nr = []
    ng = []
    nb = []
    for i in range(num_cells):
        nx.append(next_value(imgx))
        ny.append(next_value(imgy))
        nr.append(next_value(256))
        ng.append(next_value(256))
        nb.append(next_value(256))
    lines = ["P3", f"{imgx} {imgy}", "255"]
    for y in range(imgy):
        row = []
        for x in range(imgx):
            dmin = (nx[0] - x) ** 2 + (ny[0] - y) ** 2
            j = 0
            for i in range(1, num_cells):
                d = (nx[i] - x) ** 2 + (ny[i] - y) ** 2
                if d < dmin:
                    dmin = d
                    j = i
            row.append(f"{nr[j]} {ng[j]} {nb[j]}")
        lines.append(" ".join(row))
    cwd = os.path.dirname(os.path.abspath(__file__))
    with open(cwd + "/voronoi.ppm", "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("Wrote voronoi.ppm with", num_cells, "sites")


generate_voronoi_diagram(60, 60, 12)
