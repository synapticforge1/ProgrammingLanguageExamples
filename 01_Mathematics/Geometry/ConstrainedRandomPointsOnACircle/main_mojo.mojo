# Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.


def main() raises:
    var px = List[Int]()
    var py = List[Int]()
    for y in range(-15, 16):
        for x in range(-15, 16):
            var r2 = x * x + y * y
            if r2 >= 100 and r2 <= 225:
                px.append(x)
                py.append(y)

    var cells = List[Int](length=961, fill=0)
    var state = 1
    for _ in range(100):
        state = state * 48271 % 2147483647
        var k = state % len(px)
        cells[(py[k] + 15) * 31 + (px[k] + 15)] = 1

    var out = String("P3\n31 31\n255\n")
    var count = 0
    for r in range(31):
        for c in range(31):
            if c > 0:
                out += " "
            if cells[r * 31 + c] == 1:
                out += "255 0 255"
            else:
                out += "0 0 0"
            count += cells[r * 31 + c]
        out += "\n"
    with open("circle.ppm", "w") as f:
        f.write(out)
    print("Wrote circle.ppm with", count, "distinct points")
