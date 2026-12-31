// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): Pt(x=..., y=...) and Circle(x=..., y=..., r=...) lines, the radius with six decimals. Changed (D74): each circle value is rounded to 14 significant digits (fmt) so that every language prints the same digits.
// 14 significant digits (D74), shortest form with a ".0" on whole numbers, like Python's repr (the values here are never exact ties)
function fmt(x: number): string {
    const s = String(Number(x.toPrecision(14)));
    return /[.e]/.test(s) ? s : s + '.0';
}

function showPt(p: Pt): string {
    return `Pt(x=${fmt(p.x)}, y=${fmt(p.y)})`;
}

function showCircle(c: Circle): string {
    return `Circle(x=${fmt(c.x)}, y=${fmt(c.y)}, r=${fmt(c.r)})`;
}

interface Pt {
    x: number;
    y: number;
}

interface Circle {
    x: number;
    y: number;
    r: number;
}

function circles_from_p1p2r(p1: Pt, p2: Pt, r: number): [Circle, Circle] {
    if (r === 0.0) {
        throw new Error('radius of zero');
    }
    const [x1, y1] = [p1.x, p1.y];
    const [x2, y2] = [p2.x, p2.y];
    if (p1.x === p2.x && p1.y === p2.y) {
        throw new Error('coincident points gives infinite number of Circles');
    }
    // delta x, delta y between points
    const dx = x2 - x1;
    const dy = y2 - y1;
    // dist between points
    const q = Math.sqrt(dx**2 + dy**2);
    if (q > 2.0*r) {
        throw new Error('separation of points > diameter');
    }
    // halfway point
    const x3 = (x1+x2)/2;
    const y3 = (y1+y2)/2;
    // distance along the mirror line
    const d = Math.sqrt(r**2-(q/2)**2);
    // One answer
    const c1: Circle = {
        x: x3 - d*dy/q,
        y: y3 + d*dx/q,
        r: Math.abs(r)
    };
    // The other answer
    const c2: Circle = {
        x: x3 + d*dy/q,
        y: y3 - d*dx/q,
        r: Math.abs(r)
    };
    return [c1, c2];
}

(function main() {
    const testCases: [Pt, Pt, number][] = [
        [{x: 0.1234, y: 0.9876}, {x: 0.8765, y: 0.2345}, 2.0],
        [{x: 0.0000, y: 2.0000}, {x: 0.0000, y: 0.0000}, 1.0],
        [{x: 0.1234, y: 0.9876}, {x: 0.1234, y: 0.9876}, 2.0],
        [{x: 0.1234, y: 0.9876}, {x: 0.8765, y: 0.2345}, 0.5],
        [{x: 0.1234, y: 0.9876}, {x: 0.1234, y: 0.9876}, 0.0]
    ];

    for (const [p1, p2, r] of testCases) {
        console.log(`Through points:\n  ${showPt(p1)},\n  ${showPt(p2)}\n  and radius ${r.toFixed(6)}\nYou can construct the following circles:`);
        try {
            const circles = circles_from_p1p2r(p1, p2, r);
            console.log(`  ${showCircle(circles[0])}\n  ${showCircle(circles[1])}\n`);
        } catch (error) {
            if (error instanceof Error) {
                console.log(`  ERROR: ${error.message}\n`);
            }
        }
    }
})();
