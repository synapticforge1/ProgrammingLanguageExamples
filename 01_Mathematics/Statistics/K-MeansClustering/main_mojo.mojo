# Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
# Transliterated from main_go.go (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
# Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
from std.math import floor, sqrt


struct Minstd(Movable):
    var state: Int

    def __init__(out self):
        self.state = 1

    def next(mut self) -> Int:
        self.state = self.state * 48271 % 2147483647
        return self.state

    def float(mut self) -> Float64:
        return Float64(self.next()) / 2147483647.0

    def int(mut self, n: Int) -> Int:
        return self.next() % n

    def gauss(mut self, mean: Float64, stdv: Int) -> Float64:
        var total = 0
        for _ in range(12):
            total += self.next()
        return mean + Float64(stdv) * (Float64(total) / 2147483647.0 - 6.0)


def to_grid(v: Float64) -> Float64:
    return floor(v * 16.0 + 0.5) / 16.0


struct R2(Copyable, Movable):
    var x: Float64
    var y: Float64

    def __init__(out self, x: Float64, y: Float64):
        self.x = x
        self.y = y


struct R2C(Copyable, Movable):
    var p: R2
    var c: Int  # cluster number

    def __init__(out self, x: Float64, y: Float64, c: Int):
        self.p = R2(x, y)
        self.c = c


def hypot(x: Float64, y: Float64) -> Float64:
    return sqrt(x * x + y * y)


def nearest(p: R2, mean: List[R2]) -> Tuple[Int, Float64]:
    """The index of the nearest mean to a given point, and the distance to it."""
    var i_min = 0
    var d_min = hypot(p.x - mean[0].x, p.y - mean[0].y)
    for i in range(1, len(mean)):
        var d = hypot(p.x - mean[i].x, p.y - mean[i].y)
        if d < d_min:
            d_min = d
            i_min = i
    return i_min, d_min


def kmpp_seeds(mut rand: Minstd, k: Int, data: List[R2C]) -> List[R2]:
    """The ++ part: generates the initial means for the k-means algorithm."""
    var s = List[R2]()
    s.append(data[rand.int(len(data))].p.copy())
    var d2 = List[Float64](length=len(data), fill=0.0)
    while len(s) < k:
        var total = 0.0
        for j in range(len(data)):
            var d_min = nearest(data[j].p, s)[1]
            d2[j] = d_min * d_min
            total += d2[j]
        var target = rand.float() * total
        var j = 0
        total = d2[0]
        while total < target:
            j += 1
            total += d2[j]
        s.append(data[j].p.copy())
    return s^


struct Centroids(Movable):
    """The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0."""

    var mean: List[R2]
    var len: List[Int]

    def __init__(out self, k: Int, data: List[R2C]):
        self.mean = List[R2](length=k, fill=R2(0.0, 0.0))
        self.len = List[Int](length=k, fill=0)
        for p in data:
            self.mean[p.c].x += p.p.x
            self.mean[p.c].y += p.p.y
            self.len[p.c] += 1
        for i in range(k):
            if self.len[i] > 0:
                self.mean[i].x /= Float64(self.len[i])
                self.mean[i].y /= Float64(self.len[i])


def k_means(mut data: List[R2C], seeds: List[R2]):
    """Lloyd's algorithm."""
    for i in range(len(data)):
        data[i].c = nearest(data[i].p, seeds)[0]
    while True:
        var cent = Centroids(len(seeds), data)
        var changes = 0
        for i in range(len(data)):
            var c_min = nearest(data[i].p, cent.mean)[0]
            if c_min != data[i].c:
                changes += 1
                data[i].c = c_min
        if changes == 0:
            return


def kmpp(mut rand: Minstd, k: Int, mut data: List[R2C]):
    var seeds = kmpp_seeds(rand, k, data)
    k_means(data, seeds)


comptime k = 6
comptime n_points = 30000
comptime x_box = 300
comptime y_box = 200
comptime stdv = 30


def gen_ec_data(mut rand: Minstd, mut orig: List[R2], mut data: List[R2C]):
    """Picks k origin points in a box; the data are normally distributed around them."""
    for i in range(k):
        var x = rand.float() * Float64(x_box)
        var y = rand.float() * Float64(y_box)
        orig.append(R2(x, y))
        for _ in range(n_points // k):
            var px = to_grid(rand.gauss(x, stdv))
            var py = to_grid(rand.gauss(y, stdv))
            data.append(R2C(px, py, i))


def vis(mut rand: Minstd, data: List[R2C], name: String) raises:
    var colors = List[List[Int]]()
    for _ in range(k):
        var r = rand.int(10)
        var g = rand.int(10)
        var b = rand.int(10)
        colors.append([r, g, b])
    colors.append([9, 9, 9])  # the background
    var width = x_box + 2 * stdv
    var height = y_box + 2 * stdv
    var im = List[Int](length=width * height, fill=k)  # the colour number of each pixel
    for p in data:
        var imx = Int(floor(p.p.x)) + stdv
        var imy = Int(floor(Float64(y_box) - p.p.y)) + stdv
        if imx >= 0 and imx < width and imy >= 0 and imy < height:
            im[imy * width + imx] = p.c
    var out = String("P3\n{} {}\n9\n").format(width, height)
    var checksum = 0
    for y in range(height):
        var row = List[Int]()
        for x in range(width):
            row.extend(colors[im[y * width + x]].copy())
        out += " ".join(row) + "\n"
        for v in row:
            checksum = (checksum * 31 + v) % 1000003
    with open(name, "w") as f:
        f.write(out)
    print("Wrote {}: {}x{}, checksum {}".format(name, width, height, checksum))


def pad(s: String, width: Int) -> String:
    var out = s
    while out.byte_length() < width:
        out = " " + out
    return out


def fixed(v: Float64, width: Int) -> String:
    """A number with one decimal, right-aligned (format() takes no precision)."""
    var tenths = Int(floor(abs(v) * 10.0 + 0.5))
    var sign = "-" if v < 0.0 and tenths > 0 else ""
    return pad(String(sign) + String(tenths // 10) + "." + String(tenths % 10), width)


def main() raises:
    var rand = Minstd()
    var origin = List[R2]()
    var data = List[R2C]()
    gen_ec_data(rand, origin, data)
    vis(rand, data, "origin.ppm")
    print("\nData set origins:\n    x      y")
    for o in origin:
        print(fixed(o.x, 5), "", fixed(o.y, 5))

    kmpp(rand, k, data)

    print("\nCluster centroids, mean distance from centroid, number of points:")
    print("    x      y  distance  points")
    var cent = Centroids(k, data)
    var dist = List[Float64](length=k, fill=0.0)
    for p in data:
        dist[p.c] += hypot(p.p.x - cent.mean[p.c].x, p.p.y - cent.mean[p.c].y)
    for i in range(k):
        var mean = dist[i] / Float64(cent.len[i]) if cent.len[i] > 0 else 0.0
        print(fixed(cent.mean[i].x, 5), "", fixed(cent.mean[i].y, 5), "", fixed(mean, 8), "", pad(String(cent.len[i]), 6))
    print()
    vis(rand, data, "clusters.ppm")
