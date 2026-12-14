// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The hyper-rectangle bookkeeping of main_ts.ts is left out (it never affects the result). No threads or files are used.
class KdNode {
  dom_elt: Array<f64>;
  split: i32;
  left: KdNode | null;
  right: KdNode | null;

  constructor(dom_elt: Array<f64>, split: i32, left: KdNode | null, right: KdNode | null) {
    this.dom_elt = dom_elt;
    this.split = split;
    this.left = left;
    this.right = right;
  }
}

class T3 {
  nearest: Array<f64>;
  dist_sqd: f64;
  nodes_visited: i32;

  constructor(nearest: Array<f64>, dist_sqd: f64, nodes_visited: i32) {
    this.nearest = nearest;
    this.dist_sqd = dist_sqd;
    this.nodes_visited = nodes_visited;
  }
}

// asc has no closures, so the sort dimension is a global used by the comparator.
let sortDim: i32 = 0;

function byDim(a: Array<f64>, b: Array<f64>): i32 {
  const x = a[sortDim];
  const y = b[sortDim];
  return x < y ? -1 : (x > y ? 1 : 0);
}

function sqd(p1: Array<f64>, p2: Array<f64>): f64 {
  let sum: f64 = 0;
  for (let i = 0; i < p1.length; i++) {
    const d = p1[i] - p2[i];
    sum += d * d;
  }
  return sum;
}

// Construct the tree: sort on the split coordinate, take the median (largest index with the median value).
function nk2(split: i32, exset: Array<Array<f64>>): KdNode | null {
  if (exset.length == 0) {
    return null;
  }
  sortDim = split;
  exset.sort(byDim);
  let m = exset.length / 2;
  let d = exset[m];
  while (m + 1 < exset.length && exset[m + 1][split] == d[split]) {
    m += 1;
  }
  d = exset[m];
  const s2 = (split + 1) % d.length; // cycle coordinates
  return new KdNode(d, split, nk2(s2, exset.slice(0, m)), nk2(s2, exset.slice(m + 1)));
}

// Moore's table 6.4, with a count of the nodes visited.
function nn(kd: KdNode | null, target: Array<f64>, max_dist_sqd: f64): T3 {
  if (kd === null) {
    return new T3(new Array<f64>(0), Infinity, 0);
  }
  const node = changetype<KdNode>(kd);
  let nodes_visited: i32 = 1;
  const s = node.split;
  const pivot = node.dom_elt;
  let nearer_kd: KdNode | null;
  let further_kd: KdNode | null;
  if (target[s] <= pivot[s]) {
    nearer_kd = node.left;
    further_kd = node.right;
  } else {
    nearer_kd = node.right;
    further_kd = node.left;
  }

  const n1 = nn(nearer_kd, target, max_dist_sqd);
  let nearest = n1.nearest;
  let dist_sqd = n1.dist_sqd;
  nodes_visited += n1.nodes_visited;

  if (dist_sqd < max_dist_sqd) {
    max_dist_sqd = dist_sqd;
  }
  let d = (pivot[s] - target[s]) * (pivot[s] - target[s]);
  if (d > max_dist_sqd) {
    return new T3(nearest, dist_sqd, nodes_visited);
  }
  d = sqd(pivot, target);
  if (d < dist_sqd) {
    nearest = pivot;
    dist_sqd = d;
    max_dist_sqd = dist_sqd;
  }

  const n2 = nn(further_kd, target, max_dist_sqd);
  nodes_visited += n2.nodes_visited;
  if (n2.dist_sqd < dist_sqd) {
    nearest = n2.nearest;
    dist_sqd = n2.dist_sqd;
  }
  return new T3(nearest, dist_sqd, nodes_visited);
}

// asc has no toFixed: print v with 6 decimals from the value scaled to millionths.
function fixed6(v: f64): string {
  const scaled = <i64>Math.round(v * 1000000.0);
  const whole = scaled / 1000000;
  let frac = (scaled % 1000000).toString();
  while (frac.length < 6) {
    frac = "0" + frac;
  }
  return whole.toString() + "." + frac;
}

function fmt(p: Array<f64>): string {
  let s = "[";
  for (let i = 0; i < p.length; i++) {
    if (i > 0) s += ", ";
    s += fixed6(p[i]);
  }
  return s + "]";
}

function show_nearest(heading: string, root: KdNode | null, p: Array<f64>): void {
  console.log(heading + ":");
  console.log("Point:            " + fmt(p));
  const n = nn(root, p, Infinity);
  console.log("Nearest neighbor: " + fmt(n.nearest));
  console.log("Distance:         " + fixed6(Math.sqrt(n.dist_sqd)));
  console.log("Nodes visited:    " + n.nodes_visited.toString());
  console.log("");
}

// minstd generator (start 1), so every language gets the same points
let state: i64 = 1;

function random_value(): f64 {
  state = (state * 48271) % 2147483647;
  return <f64>state / 2147483647.0;
}

function random_point(k: i32): Array<f64> {
  const p = new Array<f64>(k);
  for (let i = 0; i < k; i++) {
    p[i] = random_value();
  }
  return p;
}

function random_points(k: i32, n: i32): Array<Array<f64>> {
  const pts = new Array<Array<f64>>(n);
  for (let i = 0; i < n; i++) {
    pts[i] = random_point(k);
  }
  return pts;
}

function pt2(x: f64, y: f64): Array<f64> {
  const p = new Array<f64>(2);
  p[0] = x;
  p[1] = y;
  return p;
}

function main(): void {
  const wp = new Array<Array<f64>>(6);
  wp[0] = pt2(2, 3);
  wp[1] = pt2(5, 4);
  wp[2] = pt2(9, 6);
  wp[3] = pt2(4, 7);
  wp[4] = pt2(8, 1);
  wp[5] = pt2(7, 2);
  show_nearest("Wikipedia example data", nk2(0, wp), pt2(9, 2));

  const N: i32 = 1000;
  const kd2 = nk2(0, random_points(3, N));
  show_nearest("k-d tree with " + N.toString() + " random 3D points", kd2, random_point(3));
}

main();
