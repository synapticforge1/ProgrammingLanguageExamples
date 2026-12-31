# Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): the bounding box and each area estimate print rounded to 14 significant digits (fmt), so that every language's float printing agrees.
from typing import Generator, List, Tuple

def fmt(x: float) -> str:
    return repr(float(f"{x:.14g}"))

def vdcgen(base: int = 2) -> Generator[float, None, None]:
    n = 0
    while True:
        vdc = 0
        denom = 1
        temp = n
        while temp > 0:
            denom *= base
            remainder = temp % base
            temp = temp // base
            vdc += remainder / denom
        yield vdc
        n += 1

def vdc_2d() -> Generator[Tuple[float, float], None, None]:
    gen2 = vdcgen(2)
    gen3 = vdcgen(3)
    while True:
        yield (next(gen2), next(gen3))

Circle = Tuple[float, float, float]

def bounding_box(circles: List[Circle]) -> Tuple[float, float, float, float]:
    minx, maxx, miny, maxy = float('inf'), float('-inf'), float('inf'), float('-inf')
    for x, y, r in circles:
        minx = min(minx, x - r)
        maxx = max(maxx, x + r)
        miny = min(miny, y - r)
        maxy = max(maxy, y + r)
    return (minx, maxx, miny, maxy)

def circle_is_in_circle(c1: Circle, c2: Circle) -> bool:
    x1, y1, r1 = c1
    x2, y2, r2 = c2
    dx = x2 - x1
    dy = y2 - y1
    return dx * dx + dy * dy <= (r1 - r2) * (r1 - r2)

def remove_covered_circles(circles: List[Circle]) -> None:
    i = 0
    while i < len(circles):
        c1 = circles[i]
        j = len(circles) - 1
        while j > i:
            if circle_is_in_circle(c1, circles[j]):
                circles.pop(j)
            j -= 1
        i += 1

def main():
    circles: List[Circle] = [
        (1.6417233788,  1.6121789534, 0.0848270516),
        (-1.4944608174,  1.2077959613, 1.1039549836),
        (0.6110294452, -0.6907087527, 0.9089162485),
        (0.3844862411,  0.2923344616, 0.2375743054),
        (-0.2495892950, -0.3832854473, 1.0845181219),
        (1.7813504266,  1.6178237031, 0.8162655711),
        (-0.1985249206, -0.8343333301, 0.0538864941),
        (-1.7011985145, -0.1263820964, 0.4776976918),
        (-0.4319462812,  1.4104420482, 0.7886291537),
        (0.2178372997, -0.9499557344, 0.0357871187),
        (-0.6294854565, -1.3078893852, 0.7653357688),
        (1.7952608455,  0.6281269104, 0.2727652452),
        (1.4168575317,  1.0683357171, 1.1016025378),
        (1.4637371396,  0.9463877418, 1.1846214562),
        (-0.5263668798,  1.7315156631, 1.4428514068),
        (-1.2197352481,  0.9144146579, 1.0727263474),
        (-0.1389358881,  0.1092805780, 0.7350208828),
        (1.5293954595,  0.0030278255, 1.2472867347),
        (-0.5258728625,  1.3782633069, 1.3495508831),
        (-0.1403562064,  0.2437382535, 1.3804956588),
        (0.8055826339, -0.0482092025, 0.3327165165),
        (-0.6311979224,  0.7184578971, 0.2491045282),
        (1.4685857879, -0.8347049536, 1.3670667538),
        (-0.6855727502,  1.6465021616, 1.0593087096),
        (0.0152957411,  0.0638919221, 0.9771215985),
    ]
    
    circles.sort(key=lambda c: c[2], reverse=True)

    print(f"Originally {len(circles)} circles")
    print("Bounding box: (" + ", ".join(fmt(v) for v in bounding_box(circles)) + ")")
    remove_covered_circles(circles)
    print(f"  down to {len(circles)}  due to some being wholly covered by others")
    
    minx, maxx, miny, maxy = bounding_box(circles)
    circles2 = [(x - minx, y - miny, r*r) for x, y, r in circles]
    scalex, scaley = maxx - minx, maxy - miny
    pcount, inside, last = 0, 0, ''
    
    for px, py in vdc_2d():
        pcount += 1
        px_scaled, py_scaled = px * scalex, py * scaley
        for cx, cy, cr2 in circles2:
            dx = px_scaled - cx
            dy = py_scaled - cy
            if dx * dx + dy * dy <= cr2:
                inside += 1
                break
        if pcount % 100000 == 0:
            area = (inside/pcount) * scalex * scaley
            print(f"Points: {pcount:8}, Area estimate: {fmt(area)}")
            this_area = f"{area:.4f}"
            if this_area == last:
                break
            else:
                last = this_area
    
    print(f"The value has settled to {last}")

if __name__ == "__main__":
    main()

