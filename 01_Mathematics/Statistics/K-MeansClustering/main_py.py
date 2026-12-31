# Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D29): random values come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647) instead of the random module seeded with the time.
# Changed (D84): writes the plain-text PPM files origin.ppm and clusters.ppm instead of PNG files (no Pillow); colour values run from 0 to 9, which halves the files, and each file gets a printed line with its size and a checksum.
# Changed: a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a float and every language agrees.
# Changed: the first seed is one random point (x and y came from two different points), the image is shifted by stdv so points left of or above the box show, and an empty cluster no longer divides by zero.
import math
import os

state = 1

def next_state():
    global state
    state = state * 48271 % 2147483647
    return state

def rand_float():
    return next_state() / 2147483647

def rand_int(n):
    return next_state() % n

def gauss(mean, stdv):
    total = 0
    for _ in range(12):
        total += next_state()
    return mean + stdv * (total / 2147483647 - 6)

def to_grid(v):
    return math.floor(v * 16 + 0.5) / 16

class R2:
    def __init__(self, x, y):
        self.x = x
        self.y = y

class R2C(R2):
    def __init__(self, x, y, c=0):
        super().__init__(x, y)
        self.c = c  # cluster number

def kmpp(k, data):
    kMeans(data, kmppSeeds(k, data))

def kmppSeeds(k, data):
    s = [None] * k
    first = data[rand_int(len(data))]
    s[0] = R2(first.x, first.y)
    d2 = [0] * len(data)
    for i in range(1, k):
        sum_d2 = 0
        for j, p in enumerate(data):
            _, dMin = nearest(p, s[:i])
            d2[j] = dMin * dMin
            sum_d2 += d2[j]
        target = rand_float() * sum_d2
        j = 0
        sum_d2 = d2[0]
        while sum_d2 < target:
            j += 1
            sum_d2 += d2[j]
        s[i] = R2(data[j].x, data[j].y)
    return s

def nearest(p, mean):
    iMin = 0
    dMin = math.hypot(p.x-mean[0].x, p.y-mean[0].y)
    for i in range(1, len(mean)):
        d = math.hypot(p.x-mean[i].x, p.y-mean[i].y)
        if d < dMin:
            dMin = d
            iMin = i
    return iMin, dMin

def kMeans(data, mean):
    for i, p in enumerate(data):
        cMin, _ = nearest(p, mean)
        data[i].c = cMin
    mLen = [0] * len(mean)
    while True:
        for i in range(len(mean)):
            mean[i] = R2(0, 0)
            mLen[i] = 0
        for p in data:
            mean[p.c].x += p.x
            mean[p.c].y += p.y
            mLen[p.c] += 1
        for i in range(len(mean)):
            if mLen[i] > 0:
                inv = 1 / mLen[i]
                mean[i].x *= inv
                mean[i].y *= inv
        changes = 0
        for i, p in enumerate(data):
            cMin, _ = nearest(p, mean)
            if cMin != p.c:
                changes += 1
                data[i].c = cMin
        if changes == 0:
            return

class ECParam:
    def __init__(self, k, nPoints, xBox, yBox, stdv):
        self.k = k
        self.nPoints = nPoints
        self.xBox = xBox
        self.yBox = yBox
        self.stdv = stdv

def genECData(ec):
    orig = [R2(0, 0) for _ in range(ec.k)]
    data = [R2C(0, 0) for _ in range(ec.nPoints)]
    n = 0
    for i in range(ec.k):
        x = rand_float() * ec.xBox
        y = rand_float() * ec.yBox
        orig[i] = R2(x, y)
        for _ in range(ec.nPoints // ec.k):
            data[n].x = to_grid(gauss(x, ec.stdv))
            data[n].y = to_grid(gauss(y, ec.stdv))
            data[n].c = i
            n += 1
    return orig, data

def vis(ec, data, fn):
    colors = [(rand_int(10), rand_int(10), rand_int(10)) for _ in range(ec.k)]
    bounds = (-ec.stdv, -ec.stdv, ec.xBox+ec.stdv, ec.yBox+ec.stdv)
    width, height = bounds[2]-bounds[0], bounds[3]-bounds[1]
    im = [[(9, 9, 9)] * width for _ in range(height)]
    for p in data:
        imx = math.floor(p.x)
        imy = math.floor(ec.yBox - p.y)
        if bounds[0] <= imx < bounds[2] and bounds[1] <= imy < bounds[3]:
            im[imy - bounds[1]][imx - bounds[0]] = colors[p.c]
    checksum = 0
    cwd = os.path.dirname(os.path.abspath(__file__))
    with open(f"{cwd}/{fn}", "w", newline="\n") as f:
        f.write(f"P3\n{width} {height}\n9\n")
        for row in im:
            f.write(" ".join(f"{r} {g} {b}" for r, g, b in row) + "\n")
            for rgb in row:
                for v in rgb:
                    checksum = (checksum * 31 + v) % 1000003
    print(f"Wrote {fn}: {width}x{height}, checksum {checksum}")

if __name__ == "__main__":
    ec = ECParam(6, 30000, 300, 200, 30)
    
    origin, data = genECData(ec)
    vis(ec, data, "origin.ppm")
    print("\nData set origins:")
    print("    x      y")
    for o in origin:
        print(f"{o.x:5.1f}  {o.y:5.1f}")

    kmpp(ec.k, data)
    
    print("\nCluster centroids, mean distance from centroid, number of points:")
    print("    x      y  distance  points")
    cent = [R2(0, 0) for _ in range(ec.k)]
    cLen = [0] * ec.k
    inv = [0] * ec.k
    for p in data:
        cent[p.c].x += p.x 
        cent[p.c].y += p.y 
        cLen[p.c] += 1
    for i, iLen in enumerate(cLen):
        if iLen > 0:
            inv[i] = 1 / iLen
        cent[i].x *= inv[i]
        cent[i].y *= inv[i]
    dist = [0] * ec.k
    for p in data:
        dist[p.c] += math.hypot(p.x-cent[p.c].x, p.y-cent[p.c].y)
    for i, iLen in enumerate(cLen):
        print(f"{cent[i].x:5.1f}  {cent[i].y:5.1f}  {dist[i]*inv[i]:8.1f}  {iLen:6d}")
    print()
    vis(ec, data, "clusters.ppm")
