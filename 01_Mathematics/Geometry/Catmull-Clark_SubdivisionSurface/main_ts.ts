// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (the Rosetta Code JavaScript solution counts every shared edge twice, so it leaves each vertex where it was, and it keeps coordinates, not indexes, in its faces). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.

// 14 significant digits (D74), shortest form with ".0" on whole numbers, like Python's repr (the values here are never exact ties); zero prints as 0.0
function fmt(x: number): string {
  if (x === 0) return "0.0";
  const s = String(Number(x.toPrecision(14)));
  return /[.e]/.test(s) ? s : s + ".0";
}

type Point = number[];

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
function subdivide(pts: Point[], faces: number[][]): [Point[], number[][]] {
  const np = pts.length, nf = faces.length;

  // face point: average of the face's points
  const fp: Point[] = [];
  for (let f = 0; f < nf; f++) {
    const p = [0, 0, 0];
    for (let j = 0; j < 3; j++) {
      let s = 0.0;
      for (let k = 0; k < 4; k++) s += pts[faces[f][k]][j];
      p[j] = s / 4;
    }
    fp.push(p);
  }

  // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
  const keys: number[] = [];
  for (let f = 0; f < nf; f++) {
    for (let k = 0; k < 4; k++) {
      const a = faces[f][k], b = faces[f][(k + 1) % 4];
      keys.push((Math.min(a, b) * 1000 + Math.max(a, b)) * 1000 + f);
    }
  }
  keys.sort((a, b) => a - b);
  const elo: number[] = [], ehi: number[] = [], ef1: number[] = [], ef2: number[] = [];
  const ec: Point[] = [], ep: Point[] = [];
  for (let i = 0; i < keys.length;) {
    const lo = Math.floor(keys[i] / 1000000);
    const hi = Math.floor(keys[i] / 1000) % 1000;
    const f1 = keys[i] % 1000;
    let f2 = -1;
    if (i + 1 < keys.length && Math.floor(keys[i + 1] / 1000) === Math.floor(keys[i] / 1000)) {
      f2 = keys[i + 1] % 1000;
      i += 2;
    } else {
      i += 1;
    }
    elo.push(lo); ehi.push(hi); ef1.push(f1); ef2.push(f2);
    const g2 = f2 < 0 ? f1 : f2;
    const c = [0, 0, 0], p = [0, 0, 0];
    for (let j = 0; j < 3; j++) {
      const s = pts[lo][j] + pts[hi][j];
      c[j] = s / 2;
      const t = fp[f1][j] + fp[g2][j];
      const cfp = t / 2;
      const u = c[j] + cfp;
      p[j] = u / 2;
    }
    ec.push(c);
    ep.push(p);
  }
  const ne = elo.length;

  // sums of the face points and of the edge centers around each point
  const tf: Point[] = [], te: Point[] = [];
  const cf: number[] = [], ce: number[] = [];
  for (let v = 0; v < np; v++) {
    tf.push([0, 0, 0]); te.push([0, 0, 0]); cf.push(0); ce.push(0);
  }
  for (let f = 0; f < nf; f++) {
    for (let k = 0; k < 4; k++) {
      const v = faces[f][k];
      for (let j = 0; j < 3; j++) tf[v][j] = tf[v][j] + fp[f][j];
      cf[v]++;
    }
  }
  for (let e = 0; e < ne; e++) {
    for (const v of [elo[e], ehi[e]]) {
      for (let j = 0; j < 3; j++) te[v][j] = te[v][j] + ec[e][j];
      ce[v]++;
    }
  }

  // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
  const newP: Point[] = [];
  for (let v = 0; v < np; v++) {
    const n = cf[v];
    const m1 = (n - 3.0) / n, m2 = 1.0 / n, m3 = 2.0 / n;
    const q = [0, 0, 0];
    for (let j = 0; j < 3; j++) {
      const afp = tf[v][j] / cf[v];
      const ame = te[v][j] / ce[v];
      const p1 = pts[v][j] * m1;
      const p2 = afp * m2;
      const p3 = ame * m3;
      const p4 = p1 + p2;
      q[j] = p4 + p3;
    }
    newP.push(q);
  }
  for (const p of fp) newP.push(p);
  for (const p of ep) newP.push(p);

  // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
  const newF: number[][] = [];
  for (let f = 0; f < nf; f++) {
    const q = [0, 0, 0, 0], ed = [-1, -1, -1, -1];
    for (let k = 0; k < 4; k++) {
      const a = faces[f][k], b = faces[f][(k + 1) % 4];
      const lo = Math.min(a, b), hi = Math.max(a, b);
      q[k] = a;
      for (let e = 0; e < ne; e++) {
        if (elo[e] === lo && ehi[e] === hi) { ed[k] = np + nf + e; break; }
      }
    }
    for (let k = 0; k < 4; k++) newF.push([q[k], ed[k], np + f, ed[(k + 3) % 4]]);
  }
  return [newP, newF];
}

let points: Point[] = [
  [-1.0, 1.0, 1.0], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.0], [1.0, 1.0, 1.0],
  [1.0, -1.0, -1.0], [1.0, 1.0, -1.0], [-1.0, -1.0, -1.0], [-1.0, 1.0, -1.0],
];
let faces: number[][] = [
  [0, 1, 2, 3], [3, 2, 4, 5], [5, 4, 6, 7], [7, 0, 3, 5], [7, 6, 1, 0], [6, 1, 2, 4],
];
const out: string[] = ["Catmull-Clark subdivision of a cube, 2 iterations"];
for (let i = 0; i < 2; i++) {
  [points, faces] = subdivide(points, faces);
  out.push(`iteration ${i + 1}: ${points.length} points, ${faces.length} faces`);
}
out.push("points");
points.forEach((p, i) => out.push(`${i} ${fmt(p[0])} ${fmt(p[1])} ${fmt(p[2])}`));
out.push("faces");
faces.forEach((f, i) => out.push(`${i} ${f[0]} ${f[1]} ${f[2]} ${f[3]}`));
console.log(out.join("\n"));
