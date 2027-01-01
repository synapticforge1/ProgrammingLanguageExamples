// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): fields are declared in the class body, because Node only strips types.
class Point implements Comparable<Point> {
    readonly x: number;
    readonly y: number;

    constructor(x: number, y: number) {
        this.x = x;
        this.y = y;
    }

    compareTo(other: Point): number {
        return this.x - other.x;
    }

    toString(): string {
        return `(${this.x}, ${this.y})`;
    }
}

interface Comparable<T> {
    compareTo(other: T): number;
}

function convexHull(p: Point[]): Point[] {
    if (p.length === 0) return [];
    
    p.sort((a, b) => a.compareTo(b));
    const h: Point[] = [];

    // lower hull
    for (const pt of p) {
        while (h.length >= 2 && !ccw(h[h.length - 2], h[h.length - 1], pt)) {
            h.pop();
        }
        h.push(pt);
    }

    // upper hull
    const t = h.length + 1;
    for (let i = p.length - 2; i >= 0; i--) {
        const pt = p[i];
        while (h.length >= t && !ccw(h[h.length - 2], h[h.length - 1], pt)) {
            h.pop();
        }
        h.push(pt);
    }

    h.pop();
    return h;
}

/* ccw returns true if the three points make a counter-clockwise turn */
function ccw(a: Point, b: Point, c: Point): boolean {
    return ((b.x - a.x) * (c.y - a.y)) > ((b.y - a.y) * (c.x - a.x));
}

(function main() {
    const points: Point[] = [
        new Point(16,  3), new Point(12, 17), new Point( 0,  6), new Point(-4, -6), new Point(16,  6),
        new Point(16, -7), new Point(16, -3), new Point(17, -4), new Point( 5, 19), new Point(19, -8),
        new Point( 3, 16), new Point(12, 13), new Point( 3, -4), new Point(17,  5), new Point(-3, 15),
        new Point(-3, -9), new Point( 0, 11), new Point(-9, -3), new Point(-4, -2), new Point(12, 10)
    ];

    const hull = convexHull(points);
    console.log(`Convex Hull: [${hull.map(p => p.toString()).join(', ')}]`);
})();