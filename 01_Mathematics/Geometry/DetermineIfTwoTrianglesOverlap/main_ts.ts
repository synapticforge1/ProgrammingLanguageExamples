// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): each line is the result then the expected result, written True or False (show) instead of true or false.
// @ts-ignore: module resolution error
import { matrix, det, subset, index, row} from "npm:mathjs@15.3.0";

function show(got: boolean, expected: boolean) {
  console.log(got ? "True" : "False", expected ? "True" : "False");
}

function checkTriWinding(tri: number[][], allowReversed: boolean): number[][] {
  const trisq = matrix([
    [tri[0][0], tri[0][1], 1],
    [tri[1][0], tri[1][1], 1],
    [tri[2][0], tri[2][1], 1]
  ]);
  const detTri = det(trisq);
  if (detTri < 0.0) {
    if (allowReversed) {
      const a = row(trisq, 2);
      subset(trisq, index(2, [0, 1, 2]), row(trisq, 1));
      subset(trisq, index(1, [0, 1, 2]), a);
    } else {
      throw new Error("triangle has wrong winding direction");
    }
  }
  return trisq.toArray() as number[][];
}

function triTri2D(
  t1: number[][],
  t2: number[][],
  eps = 0.0,
  allowReversed = false,
  onBoundary = true
): boolean {
  const t1s = checkTriWinding(t1, allowReversed);
  const t2s = checkTriWinding(t2, allowReversed);

  const chkEdge = onBoundary
    ? (x: number[][]) => det(matrix(x)) < eps
    : (x: number[][]) => det(matrix(x)) <= eps;

  for (let i = 0; i < 3; i++) {
    const edge = [
      [t1s[i % 3][0], t1s[i % 3][1], 1],
      [t1s[(i + 1) % 3][0], t1s[(i + 1) % 3][1], 1]
    ];

    if (
      chkEdge([...edge, t2s[0]]) &&
      chkEdge([...edge, t2s[1]]) &&
      chkEdge([...edge, t2s[2]])
    ) {
      return false;
    }
  }

  for (let i = 0; i < 3; i++) {
    const edge = [
      [t2s[i % 3][0], t2s[i % 3][1], 1],
      [t2s[(i + 1) % 3][0], t2s[(i + 1) % 3][1], 1]
    ];

    if (
      chkEdge([...edge, t1s[0]]) &&
      chkEdge([...edge, t1s[1]]) &&
      chkEdge([...edge, t1s[2]])
    ) {
      return false;
    }
  }

  return true;
}

(function main() {
  let t1 = [[0, 0], [5, 0], [0, 5]];
  let t2 = [[0, 0], [5, 0], [0, 6]];
  show(triTri2D(t1, t2), true);

  t1 = [[0, 0], [0, 5], [5, 0]];
  t2 = [[0, 0], [0, 6], [5, 0]];
  show(triTri2D(t1, t2, 0, true), true);

  t1 = [[0, 0], [5, 0], [0, 5]];
  t2 = [[-10, 0], [-5, 0], [-1, 6]];
  show(triTri2D(t1, t2), false);

  t1 = [[0, 0], [5, 0], [2.5, 5]];
  t2 = [[0, 4], [2.5, -1], [5, 4]];
  show(triTri2D(t1, t2), true);

  t1 = [[0, 0], [1, 1], [0, 2]];
  t2 = [[2, 1], [3, 0], [3, 2]];
  show(triTri2D(t1, t2), false);

  t1 = [[0, 0], [1, 1], [0, 2]];
  t2 = [[2, 1], [3, -2], [3, 4]];
  show(triTri2D(t1, t2), false);

  t1 = [[0, 0], [1, 0], [0, 1]];
  t2 = [[1, 0], [2, 0], [1, 1]];
  show(triTri2D(t1, t2, 0, false, true), true);

  t1 = [[0, 0], [1, 0], [0, 1]];
  t2 = [[1, 0], [2, 0], [1, 1]];
  show(triTri2D(t1, t2, 0, false, false), false);
}).call(this)