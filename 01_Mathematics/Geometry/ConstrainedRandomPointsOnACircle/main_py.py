# Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D84): writes the 31x31 grid (one pixel per cell, magenta on black) as the plain-text PPM circle.ppm instead of a 600x600 PIL PNG.
# Changed (D29): the points come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404) instead of random.choice.
import os

if __name__ == "__main__":
    points = []
    for y in range(-15, 16):
        for x in range(-15, 16):
            if 100 <= x * x + y * y <= 225:  # 10 <= sqrt(x^2 + y^2) <= 15, in integers
                points.append((x, y))

    grid = [[0] * 31 for _ in range(31)]
    state = 1
    for _ in range(100):
        state = state * 48271 % 2147483647
        x, y = points[state % len(points)]
        grid[y + 15][x + 15] = 1

    cwd = os.path.dirname(os.path.abspath(__file__))
    lines = ["P3", "31 31", "255"]
    for row in grid:
        lines.append(" ".join("255 0 255" if v else "0 0 0" for v in row))
    with open(cwd + "/circle.ppm", "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("Wrote circle.ppm with", sum(map(sum, grid)), "distinct points")
