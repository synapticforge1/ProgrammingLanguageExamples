// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// (the m items chosen, the rest)
class Choice {
  constructor(public x: i32[], public y: i32[]) {}
}

function prepend(first: i32, xs: i32[]): i32[] {
  const r: i32[] = [first];
  for (let i = 0; i < xs.length; i++) r.push(xs[i]);
  return r;
}

// m items chosen from n items, the rest
function choose(xs: i32[], n: i32, m: i32): Choice[] {
  const res: Choice[] = [];
  if (m == 0) {
    res.push(new Choice([], xs));
    return res;
  }
  if (n == m) {
    res.push(new Choice(xs, []));
    return res;
  }
  const first = xs[0];
  const tail = xs.slice(1);
  const a = choose(tail, n - 1, m - 1);
  for (let i = 0; i < a.length; i++) res.push(new Choice(prepend(first, a[i].x), a[i].y));
  const b = choose(tail, n - 1, m);
  for (let i = 0; i < b.length; i++) res.push(new Choice(b[i].x, prepend(first, b[i].y)));
  return res;
}

function go(s: i32[], n: i32, ys: i32[], at: i32): i32[][][] {
  const res: i32[][][] = [];
  if (at == ys.length) {
    res.push([]);
    return res;
  }
  const y = ys[at];
  const cs = choose(s, n, y);
  for (let i = 0; i < cs.length; i++) {
    const rs = go(cs[i].y, n - y, ys, at + 1);
    for (let j = 0; j < rs.length; j++) {
      const p: i32[][] = [cs[i].x];
      for (let k = 0; k < rs[j].length; k++) p.push(rs[j][k]);
      res.push(p);
    }
  }
  return res;
}

function partitions(xs: i32[]): i32[][][] {
  let n: i32 = 0;
  const s: i32[] = [];
  for (let i = 0; i < xs.length; i++) n += xs[i];
  for (let i: i32 = 1; i <= n; i++) s.push(i);
  return go(s, n, xs, 0);
}

function showList(xs: i32[]): string {
  let r = "[";
  for (let i = 0; i < xs.length; i++) {
    if (i > 0) r += ", ";
    r += xs[i].toString();
  }
  return r + "]";
}

function main(): void {
  console.log("Tests of the partitions function:");
  const tests: i32[][] = [[2, 0, 2], [1, 1, 1]];
  for (let t = 0; t < tests.length; t++) {
    console.log("");
    console.log("partitions(" + showList(tests[t]) + ") -> ");
    console.log("");
    const ps = partitions(tests[t]);
    for (let i = 0; i < ps.length; i++) {
      let line = "    [";
      for (let j = 0; j < ps[i].length; j++) {
        if (j > 0) line += ", ";
        line += showList(ps[i][j]);
      }
      console.log(line + "]");
    }
  }
}

main();
