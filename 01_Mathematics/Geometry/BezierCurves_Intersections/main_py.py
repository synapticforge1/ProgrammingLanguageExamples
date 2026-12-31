# Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class BernsteinSpline:
    def __init__(self):
        self.b0 = 0.0
        self.b1 = 0.0
        self.b2 = 0.0

class SpowerSpline:
    def __init__(self):
        self.c0 = 0.0
        self.c1 = 0.0
        self.c2 = 0.0

class SpowerCurve:
    def __init__(self):
        self.x = SpowerSpline()
        self.y = SpowerSpline()

def bernsteinSplineToSpower(S):
    T = SpowerSpline()
    T.c0 = S.b0
    T.c1 = (2 * S.b1) - S.b0 - S.b2
    T.c2 = S.b2
    return T

def spowerSplinePortion(S, t0, t1):
    t0_t0 = t0 * t0
    t0_t1 = t0 * t1
    t1_t1 = t1 * t1
    c2p1m0 = S.c2 + S.c1 - S.c0

    T = SpowerSpline()
    T.c0 = S.c0 + (c2p1m0 * t0) - (S.c1 * t0_t0)
    T.c1 = (S.c1 * t1_t1) - (2 * S.c1 * t0_t1) + (S.c1 * t0_t0)
    T.c2 = S.c0 + (c2p1m0 * t1) - (S.c1 * t1_t1)
    return T

def spowerCurvePortion(C, t0, t1):
    D = SpowerCurve()
    D.x = spowerSplinePortion(C.x, t0, t1)
    D.y = spowerSplinePortion(C.y, t0, t1)
    return D

def flatEnough(C, tol):
    cx0, cx1, cx2 = C.x.c0, C.x.c1, C.x.c2
    cy0, cy1, cy2 = C.y.c0, C.y.c1, C.y.c2
    dx = cx2 - cx0
    dy = cy2 - cy0
    error_squared = 0.125 * ((cx1 * cx1) + (cy1 * cy1))
    length_squared = (dx * dx) + (dy * dy)
    return (error_squared <= length_squared * tol * tol)

def testLineSegmentIntersection(ax0, ax1, ay0, ay1, bx0, bx1, by0, by1):
    anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0)
    bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
    denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0))
    ta = anumer / denom   # Parameter of segment a.
    tb = bnumer / denom   # Parameter of segment b.
    theyIntersect = (0 <= ta <= 1 and 0 <= tb <= 1)
    if theyIntersect:
        x = ((1 - ta) * ax0) + (ta * ax1)
        y = ((1 - ta) * ay0) + (ta * ay1)
        return theyIntersect, x, y
    return theyIntersect, None, None

def tooClose(x, y, xs, ys, numPoints, spacing):
    return any(abs(x - xs[i]) < spacing and abs(y - ys[i]) < spacing for i in range(numPoints))

def recursion(tp0, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints):
    if numPoints[0] == maxPoints:
        return
    elif not flatEnough(spowerCurvePortion(P, tp0, tp1), tol):
        tp_half = (0.5 * tp0) + (0.5 * tp1)
        if not flatEnough(spowerCurvePortion(Q, tq0, tq1), tol):
            tq_half = (0.5 * tq0) + (0.5 * tq1)
            recursion(tp0, tp_half, tq0, tq_half, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
            recursion(tp0, tp_half, tq_half, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
            recursion(tp_half, tp1, tq0, tq_half, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
            recursion(tp_half, tp1, tq_half, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
        else:
            recursion(tp0, tp_half, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
            recursion(tp_half, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
    elif not flatEnough(spowerCurvePortion(Q, tq0, tq1), tol):
        tq_half = (0.5 * tq0) + (0.5 * tq1)
        recursion(tp0, tp1, tq0, tq_half, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
        recursion(tp0, tp1, tq_half, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints)
    else:
        P1 = spowerCurvePortion(P, tp0, tp1)
        Q1 = spowerCurvePortion(Q, tq0, tq1)
        theyIntersect, x, y = testLineSegmentIntersection(P1.x.c0, P1.x.c2, P1.y.c0, P1.y.c2,
                                                          Q1.x.c0, Q1.x.c2, Q1.y.c0, Q1.y.c2)
        if theyIntersect and not tooClose(x, y, xs, ys, numPoints[0], spacing):
            xs[numPoints[0]] = x
            ys[numPoints[0]] = y
            numPoints[0] += 1

def findIntersections(P, Q, flatnessTolerance, pointSpacing, maxPoints):
    xs = [0.0] * maxPoints
    ys = [0.0] * maxPoints
    numPoints = [0]
    recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, maxPoints, xs, ys, numPoints)
    return xs[:numPoints[0]], ys[:numPoints[0]]

if __name__ == "__main__":
    bPx = BernsteinSpline()
    bPx.b0, bPx.b1, bPx.b2 = -1, 0, 1

    bPy = BernsteinSpline()
    bPy.b0, bPy.b1, bPy.b2 = 0, 10, 0

    bQx = BernsteinSpline()
    bQx.b0, bQx.b1, bQx.b2 = 2, -8, 2

    bQy = BernsteinSpline()
    bQy.b0, bQy.b1, bQy.b2 = 1, 2, 3

    Px = bernsteinSplineToSpower(bPx)
    Py = bernsteinSplineToSpower(bPy)
    Qx = bernsteinSplineToSpower(bQx)
    Qy = bernsteinSplineToSpower(bQy)

    P = SpowerCurve()
    P.x, P.y = Px, Py

    Q = SpowerCurve()
    Q.x, Q.y = Qx, Qy

    flatnessTolerance = 0.001
    pointSpacing = 0.000001  # Max norm minimum spacing.

    maxPoints = 10

    xs, ys = findIntersections(P, Q, flatnessTolerance, pointSpacing, maxPoints)

    for x, y in zip(xs, ys):
        print(f"({x:.6f}, {y:.6f})")