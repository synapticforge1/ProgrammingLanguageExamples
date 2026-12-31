# Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.


struct Rng(Copyable, Movable):
    var state: Int

    def __init__(out self):
        self.state = 1

    def next_value(mut self, limit: Int) -> Int:
        self.state = self.state * 48271 % 2147483647
        return self.state % limit


def main() raises:
    comptime w = 60
    comptime h = 60
    comptime n = 12
    var rng = Rng()
    var nx = List[Int]()
    var ny = List[Int]()
    var nr = List[Int]()
    var ng = List[Int]()
    var nb = List[Int]()
    for _ in range(n):
        nx.append(rng.next_value(w))
        ny.append(rng.next_value(h))
        nr.append(rng.next_value(256))
        ng.append(rng.next_value(256))
        nb.append(rng.next_value(256))

    var out = String("P3\n") + String(w) + " " + String(h) + "\n255\n"
    for y in range(h):
        for x in range(w):
            var dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y)
            var j = 0
            for i in range(1, n):
                var d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y)
                if d < dmin:
                    dmin = d
                    j = i
            if x > 0:
                out += " "
            out += String(nr[j]) + " " + String(ng[j]) + " " + String(nb[j])
        out += "\n"
    with open("voronoi.ppm", "w") as f:
        f.write(out)
    print("Wrote voronoi.ppm with", n, "sites")
