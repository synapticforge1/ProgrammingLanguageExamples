// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): ", " between values and points, and a whole number prints with ".0" (fmt).
// Changed (D92): main runs directly; import.meta.main needs Node 24.
function fmt(x: number): string {
    const s = String(x);
    return Number.isInteger(x) ? s + ".0" : s;
}

function centroid(pts: number[][]): void {
    const n = pts.length;
    const d = pts[0].length;
    const ctr = new Array(d).fill(0);

    for (let j = 0; j < d; j++) {
        for (let i = 0; i < n; i++) {
            ctr[j] += pts[i][j];
        }
        ctr[j] /= n;
    }

    console.log(`{${pts.map(point => `{${point.map(fmt).join(', ')}}`).join(', ')}} => Centroid: {${ctr.map(fmt).join(', ')}}`);
}

const pts1 = [[1.0], [2.0], [3.0]];
const pts2 = [[8.0, 2.0], [0.0, 0.0]];
const pts3 = [[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]];
const pts4 = [[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]];
const pts5 = [[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]];

centroid(pts1);
centroid(pts2);
centroid(pts3);
centroid(pts4);
centroid(pts5);