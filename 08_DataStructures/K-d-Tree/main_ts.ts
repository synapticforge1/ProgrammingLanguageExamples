// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D18): fixed minstd points, 1000 points as the task asks, no timing, fixed 6-decimal output.
class KdNode {
    dom_elt: number[];
    split: number;
    left: KdNode | null;
    right: KdNode | null;

    constructor(dom_elt: number[], split: number, left: KdNode | null, right: KdNode | null) {
        this.dom_elt = dom_elt;
        this.split = split;
        this.left = left;
        this.right = right;
    }
}

class Orthotope {
    min: number[];
    max: number[];

    constructor(mi: number[], ma: number[]) {
        this.min = mi;
        this.max = ma;
    }
}

class KdTree {
    n: KdNode | null;
    bounds: Orthotope;

    constructor(pts: number[][], bounds: Orthotope) {
        const nk2 = (split: number, exset: number[][]): KdNode | null => {
            if (exset.length === 0) {
                return null;
            }
            exset.sort((a, b) => a[split] - b[split]);
            let m = Math.floor(exset.length / 2);
            let d = exset[m];
            while (m + 1 < exset.length && exset[m + 1][split] === d[split]) {
                m += 1;
            }
            d = exset[m];

            const s2 = (split + 1) % d.length;  // cycle coordinates
            return new KdNode(d, split, nk2(s2, exset.slice(0, m)),
                                        nk2(s2, exset.slice(m + 1)));
        };
        this.n = nk2(0, pts);
        this.bounds = bounds;
    }
}

interface T3 {
    nearest: number[];
    dist_sqd: number;
    nodes_visited: number;
}

function sqd(p1: number[], p2: number[]): number {
    return p1.reduce((sum, c1, i) => sum + Math.pow(c1 - p2[i], 2), 0);
}

function find_nearest(k: number, t: KdTree, p: number[]): T3 {
    function nn(kd: KdNode | null, target: number[], hr: Orthotope, max_dist_sqd: number): T3 {
        if (kd === null) {
            return { nearest: new Array(k).fill(0), dist_sqd: Infinity, nodes_visited: 0 };
        }

        let nodes_visited = 1;
        const s = kd.split;
        const pivot = kd.dom_elt;
        const left_hr = JSON.parse(JSON.stringify(hr));
        const right_hr = JSON.parse(JSON.stringify(hr));
        left_hr.max[s] = pivot[s];
        right_hr.min[s] = pivot[s];

        let nearer_kd: KdNode | null, nearer_hr: Orthotope, further_kd: KdNode | null, further_hr: Orthotope;
        if (target[s] <= pivot[s]) {
            [nearer_kd, nearer_hr] = [kd.left, left_hr];
            [further_kd, further_hr] = [kd.right, right_hr];
        } else {
            [nearer_kd, nearer_hr] = [kd.right, right_hr];
            [further_kd, further_hr] = [kd.left, left_hr];
        }

        const n1 = nn(nearer_kd, target, nearer_hr, max_dist_sqd);
        let nearest = n1.nearest;
        let dist_sqd = n1.dist_sqd;
        nodes_visited += n1.nodes_visited;

        if (dist_sqd < max_dist_sqd) {
            max_dist_sqd = dist_sqd;
        }
        const d = Math.pow(pivot[s] - target[s], 2);
        if (d > max_dist_sqd) {
            return { nearest, dist_sqd, nodes_visited };
        }
        const d2 = sqd(pivot, target);
        if (d2 < dist_sqd) {
            nearest = pivot;
            dist_sqd = d2;
            max_dist_sqd = dist_sqd;
        }

        const n2 = nn(further_kd, target, further_hr, max_dist_sqd);
        nodes_visited += n2.nodes_visited;
        if (n2.dist_sqd < dist_sqd) {
            nearest = n2.nearest;
            dist_sqd = n2.dist_sqd;
        }

        return { nearest, dist_sqd, nodes_visited };
    }

    return nn(t.n, p, t.bounds, Infinity);
}

function fmt(p: number[]): string {
    return "[" + p.map((c) => c.toFixed(6)).join(", ") + "]";
}

function show_nearest(k: number, heading: string, kd: KdTree, p: number[]): void {
    console.log(heading + ":");
    console.log("Point:            " + fmt(p));
    const n = find_nearest(k, kd, p);
    console.log("Nearest neighbor: " + fmt(n.nearest));
    console.log("Distance:         " + Math.sqrt(n.dist_sqd).toFixed(6));
    console.log("Nodes visited:    " + n.nodes_visited);
    console.log();
}

// Changed: minstd generator (state * 48271 mod 2147483647, start 1) so every language gets the same points.
let state = 1;

function random_value(): number {
    state = (state * 48271) % 2147483647;
    return state / 2147483647.0;
}

function random_point(k: number): number[] {
    return Array.from({ length: k }, () => random_value());
}

function random_points(k: number, n: number): number[][] {
    return Array.from({ length: n }, () => random_point(k));
}

function main(): void {
    const P = (...coords: number[]): number[] => coords;
    const kd1 = new KdTree([P(2, 3), P(5, 4), P(9, 6), P(4, 7), P(8, 1), P(7, 2)],
                  new Orthotope(P(0, 0), P(10, 10)));
    show_nearest(2, "Wikipedia example data", kd1, P(9, 2));

    const N = 1000;
    const kd2 = new KdTree(random_points(3, N), new Orthotope(P(0, 0, 0), P(1, 1, 1)));
    const text = (...parts: any[]): string => parts.map(String).join("");
    show_nearest(2, text("k-d tree with ", N, " random 3D points"),
                 kd2, random_point(3));
}

main();

