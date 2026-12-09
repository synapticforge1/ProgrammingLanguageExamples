import random
import time
import math

n = int(1e6)
scale = 100.0

class XY:
    def __init__(self, x, y, key=0):
        self.x = x
        self.y = y
        self.key = key

def d(p1, p2):
    return math.hypot(p2.x - p1.x, p2.y - p1.y)

def closest_pair(s):
    if len(s) < 2:
        raise ValueError("2 points required")
    dxi = None
    
    for i in range(1, len(s) + 1):
        rp = i % len(s)
        xi = s[rp]
        dxi = 2 * scale
        for p, xn in enumerate(s):
            if p != rp:
                dq = d(xi, xn)
                if dq < dxi:
                    dxi = dq
        
        invB = 3 / dxi
        mx = int(scale * invB) + 1
        
        hm = {}
        for ip, p in enumerate(s):
            key = int(p.x * invB) * mx + int(p.y * invB)
            s[ip].key = key
            hm[key] = hm.get(key, 0) + 1
        
        s2 = []
        nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1]
        for i, p in enumerate(s):
            nn = 0
            for ofs in nx:
                nn += hm.get(p.key + ofs, 0)
                if nn > 1:
                    s2.append(s[i])
                    break
        
        if not s2:
            break
        s = s2
    
    invB = 1 / dxi
    mx = int(scale * invB) + 1
    hm = {}
    for i, p in enumerate(s):
        key = int(p.x * invB) * mx + int(p.y * invB)
        s[i].key = key
        hm.setdefault(key, []).append(i)
    
    min_dist = scale * 2
    p1 = p2 = None
    for ip, p in enumerate(s):
        for ofs in nx:
            for iq in hm.get(p.key + ofs, []):
                if ip != iq:
                    d1 = d(p, s[iq])
                    if d1 < min_dist:
                        min_dist = d1
                        p1, p2 = p, s[iq]
    return p1, p2

random.seed(time.time())
points = [XY(random.random() * scale, random.random() * scale) for _ in range(n)]
p1, p2 = closest_pair(points)
if p1 and p2:
    print(p1.__dict__, p2.__dict__)
    print("distance:", d(p1, p2))