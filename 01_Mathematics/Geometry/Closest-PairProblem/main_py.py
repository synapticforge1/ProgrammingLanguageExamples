# Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D29): the points come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647;
# a coordinate is (state mod 100000000) / 1e6, x then y), 20000 points instead of 1e6, and the output is fixed
# decimals (coordinates exact to 6, distance to 10) so every language prints the same text.
import math
from dataclasses import dataclass
from typing import List, Tuple, Optional

@dataclass
class XY:
    x: float
    y: float
    key: int = 0

def distance(p1: XY, p2: XY) -> float:
    return math.sqrt((p2.x - p1.x)**2 + (p2.y - p1.y)**2)

def closest_pair(s: List[XY]) -> Optional[Tuple[XY, XY]]:
    if len(s) < 2:
        raise ValueError("2 points required")
    
    dxi = 0.0
    scale = 100.0
    
    for j in range(1, len(s) + 1):
        rp = j % len(s)
        xi = s[rp]
        dxi = 2 * scale
        
        for p in range(len(s)):
            if p != rp:
                dq = distance(xi, s[p])
                if dq < dxi:
                    dxi = dq
        
        inv_b = 3 / dxi
        mx = int(scale * inv_b) + 1
        hm = {}
        
        for ip in range(len(s)):
            p = s[ip]
            key = int(p.x * inv_b) * mx + int(p.y * inv_b)
            s[ip].key = key
            hm[key] = hm.get(key, 0) + 1
        
        s2 = []
        nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1]
        
        for i in range(len(s)):
            p = s[i]
            nn = 0
            for ofs in nx:
                key = p.key + ofs
                nn += hm.get(key, 0)
                if nn > 1:
                    s2.append(s[i])
                    break
        
        if not s2:
            break
        
        s.clear()
        s.extend(s2)
    
    inv_b2 = 1 / dxi
    mx2 = int(scale * inv_b2) + 1
    hm2 = {}
    
    for i in range(len(s)):
        p = s[i]
        key = int(p.x * inv_b2) * mx2 + int(p.y * inv_b2)
        s[i].key = key
        if key not in hm2:
            hm2[key] = []
        hm2[key].append(i)
    
    min_dist = scale * 2
    p1 = None
    p2 = None
    nx2 = [-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1]
    
    for ip in range(len(s)):
        p = s[ip]
        for ofs in nx2:
            key = p.key + ofs
            if key in hm2:
                for iq in hm2[key]:
                    if ip != iq:
                        d1 = distance(p, s[iq])
                        if d1 < min_dist:
                            min_dist = d1
                            p1 = p
                            p2 = s[iq]
    
    return (p1, p2) if p1 and p2 else None

if __name__ == "__main__":
    scale = 100.0
    n = 20000
    state = 1

    def coord() -> float:
        global state
        state = state * 48271 % 2147483647
        return (state % 100000000) / 1e6

    points = []
    for _ in range(n):
        x = coord()
        y = coord()
        points.append(XY(x, y))
    result = closest_pair(points)

    if result:
        p1, p2 = result
        print(f"Point 1: {{X: {p1.x:.6f}, Y: {p1.y:.6f}}}")
        print(f"Point 2: {{X: {p2.x:.6f}, Y: {p2.y:.6f}}}")
        print(f"Distance: {distance(p1, p2):.10f}")
