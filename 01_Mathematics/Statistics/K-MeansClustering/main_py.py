# /// script
# dependencies = [
#     "pillow>=12.1.0",
# ]
# ///
import random
import math
import time
from PIL import Image, ImageDraw # type: ignore
import os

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
    s[0] = R2(data[random.randint(0, len(data)-1)].x, data[random.randint(0, len(data)-1)].y)
    d2 = [0] * len(data)
    for i in range(1, k):
        sum_d2 = 0
        for j, p in enumerate(data):
            _, dMin = nearest(p, s[:i])
            d2[j] = dMin * dMin
            sum_d2 += d2[j]
        target = random.random() * sum_d2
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
    random.seed(int(time.time() * 1000))
    orig = [R2(0, 0) for _ in range(ec.k)]
    data = [R2C(0, 0) for _ in range(ec.nPoints)]
    n = 0
    for i in range(ec.k):
        x = random.random() * ec.xBox
        y = random.random() * ec.yBox
        orig[i] = R2(x, y)
        for _ in range(ec.nPoints // ec.k):
            data[n].x = random.gauss(x, ec.stdv)
            data[n].y = random.gauss(y, ec.stdv)
            data[n].c = i
            n += 1
    return orig, data

def vis(ec, data, fn):
    colors = [(random.randint(0, 255), random.randint(0, 255), random.randint(0, 255)) for _ in range(ec.k)]
    bounds = (-ec.stdv, -ec.stdv, ec.xBox+ec.stdv, ec.yBox+ec.stdv)
    im = Image.new('RGB', (bounds[2]-bounds[0], bounds[3]-bounds[1]), color='white')
    draw = ImageDraw.Draw(im)
    for p in data:
        imx = math.floor(p.x)
        imy = math.floor(ec.yBox - p.y)
        if bounds[0] <= imx < bounds[2] and bounds[1] <= imy < bounds[3]:
            draw.point((int(imx), int(imy)), fill=colors[p.c])
    cwd = os.path.dirname(os.path.abspath(__file__))
    im.save(f"{cwd}\{fn}.png")

if __name__ == "__main__":
    ec = ECParam(6, 30000, 300, 200, 30)
    
    origin, data = genECData(ec)
    vis(ec, data, "/rsc/origin_py")
    print("Data set origins:")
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
        inv[i] = 1 / iLen
        cent[i].x *= inv[i]
        cent[i].y *= inv[i]
    dist = [0] * ec.k
    for p in data:
        dist[p.c] += math.hypot(p.x-cent[p.c].x, p.y-cent[p.c].y)
    for i, iLen in enumerate(cLen):
        print(f"{cent[i].x:5.1f}  {cent[i].y:5.1f}  {dist[i]*inv[i]:8.1f}  {iLen:6d}")
    vis(ec, data, "/rsc/clusters_py")