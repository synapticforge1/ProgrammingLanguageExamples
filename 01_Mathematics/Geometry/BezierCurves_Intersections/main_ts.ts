// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class BernsteinSpline {
    b0: number = 0.0;
    b1: number = 0.0;
    b2: number = 0.0;
}

class SpowerSpline {
    c0: number = 0.0;
    c1: number = 0.0;
    c2: number = 0.0;
}

class SpowerCurve {
    x: SpowerSpline = new SpowerSpline();
    y: SpowerSpline = new SpowerSpline();
}

function bernsteinSplineToSpower(S: BernsteinSpline): SpowerSpline {
    const T = new SpowerSpline();
    T.c0 = S.b0;
    T.c1 = (2 * S.b1) - S.b0 - S.b2;
    T.c2 = S.b2;
    return T;
}

function spowerSplinePortion(S: SpowerSpline, t0: number, t1: number): SpowerSpline {
    const t0_t0 = t0 * t0;
    const t0_t1 = t0 * t1;
    const t1_t1 = t1 * t1;
    const c2p1m0 = S.c2 + S.c1 - S.c0;

    const T = new SpowerSpline();
    T.c0 = S.c0 + (c2p1m0 * t0) - (S.c1 * t0_t0);
    T.c1 = (S.c1 * t1_t1) - (2 * S.c1 * t0_t1) + (S.c1 * t0_t0);
    T.c2 = S.c0 + (c2p1m0 * t1) - (S.c1 * t1_t1);
    return T;
}

function spowerCurvePortion(C: SpowerCurve, t0: number, t1: number): SpowerCurve {
    const D = new SpowerCurve();
    D.x = spowerSplinePortion(C.x, t0, t1);
    D.y = spowerSplinePortion(C.y, t0, t1);
    return D;
}

function flatEnough(C: SpowerCurve, tol: number): boolean {
    const cx0 = C.x.c0, cx1 = C.x.c1, cx2 = C.x.c2;
    const cy0 = C.y.c0, cy1 = C.y.c1, cy2 = C.y.c2;
    const dx = cx2 - cx0;
    const dy = cy2 - cy0;
    const errorSquared = 0.125 * ((cx1 * cx1) + (cy1 * cy1));
    const lengthSquared = (dx * dx) + (dy * dy);
    return errorSquared <= lengthSquared * tol * tol;
}

function testLineSegmentIntersection(
    ax0: number, ax1: number, ay0: number, ay1: number,
    bx0: number, bx1: number, by0: number, by1: number
): [boolean, number | null, number | null] {
    const anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0);
    const bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
    const denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0));

    if (Math.abs(denom) < 1e-10) {
        return [false, null, null];
    }

    const ta = anumer / denom;
    const tb = bnumer / denom;
    const theyIntersect = (0 <= ta && ta <= 1 && 0 <= tb && tb <= 1);
    if (theyIntersect) {
        const x = ((1 - ta) * ax0) + (ta * ax1);
        const y = ((1 - ta) * ay0) + (ta * ay1);
        return [theyIntersect, x, y];
    }
    return [theyIntersect, null, null];
}

function tooClose(x: number, y: number, xs: number[], ys: number[], numPoints: number, spacing: number): boolean {
    for (let i = 0; i < numPoints; i++) {
        if (Math.abs(x - xs[i]) < spacing && Math.abs(y - ys[i]) < spacing) {
            return true;
        }
    }
    return false;
}

function recursion(tp0: number, tp1: number, tq0: number, tq1: number, P: SpowerCurve, Q: SpowerCurve,
    tol: number, spacing: number, maxPoints: number, xs: number[], ys: number[], numPoints: number[]): void {
    if (numPoints[0] === maxPoints) {
        return;
    } else if (!flatEnough(spowerCurvePortion(P, tp0, tp1), tol)) {
        const tpHalf = (0.5 * tp0) + (0.5 * tp1);
        if (!flatEnough(spowerCurvePortion(Q, tq0, tq1), tol)) {
            const tqHalf = (0.5 * tq0) + (0.5 * tq1);
            recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
            recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
            recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
            recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
        } else {
            recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
            recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
        }
    } else if (!flatEnough(spowerCurvePortion(Q, tq0, tq1), tol)) {
        const tqHalf = (0.5 * tq0) + (0.5 * tq1);
        recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
        recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys, numPoints);
    } else {
        const P1 = spowerCurvePortion(P, tp0, tp1);
        const Q1 = spowerCurvePortion(Q, tq0, tq1);
        const [theyIntersect, x, y] = testLineSegmentIntersection(
            P1.x.c0, P1.x.c2, P1.y.c0, P1.y.c2,
            Q1.x.c0, Q1.x.c2, Q1.y.c0, Q1.y.c2
        );
        if (theyIntersect && x !== null && y !== null && !tooClose(x, y, xs, ys, numPoints[0], spacing)) {
            xs[numPoints[0]] = x;
            ys[numPoints[0]] = y;
            numPoints[0]++;
        }
    }
}

function findIntersections(P: SpowerCurve, Q: SpowerCurve, flatnessTolerance: number, pointSpacing: number, maxPoints: number): [number[], number[]] {
    const xs: number[] = new Array(maxPoints).fill(0.0);
    const ys: number[] = new Array(maxPoints).fill(0.0);
    const numPoints: number[] = [0];
    recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, maxPoints, xs, ys, numPoints);
    return [xs.slice(0, numPoints[0]), ys.slice(0, numPoints[0])];
}

(function main(): void {
    const bPx = new BernsteinSpline();
    bPx.b0 = -1; bPx.b1 = 0; bPx.b2 = 1;
    const bPy = new BernsteinSpline();
    bPy.b0 = 0; bPy.b1 = 10; bPy.b2 = 0;
    const bQx = new BernsteinSpline();
    bQx.b0 = 2; bQx.b1 = -8; bQx.b2 = 2;
    const bQy = new BernsteinSpline();
    bQy.b0 = 1; bQy.b1 = 2; bQy.b2 = 3;

    const Px = bernsteinSplineToSpower(bPx);
    const Py = bernsteinSplineToSpower(bPy);
    const Qx = bernsteinSplineToSpower(bQx);
    const Qy = bernsteinSplineToSpower(bQy);

    const P = new SpowerCurve();
    P.x = Px; P.y = Py;
    const Q = new SpowerCurve();
    Q.x = Qx; Q.y = Qy;

    const flatnessTolerance = 0.001;
    const pointSpacing = 0.000001;
    const maxPoints = 10;

    const [xs, ys] = findIntersections(P, Q, flatnessTolerance, pointSpacing, maxPoints);

    for (let i = 0; i < xs.length; i++) {
        console.log(`(${xs[i].toFixed(6)}, ${ys[i].toFixed(6)})`);
    }
})();