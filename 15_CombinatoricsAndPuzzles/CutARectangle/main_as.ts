// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no closures over locals, so the grid and sizes are globals.
let grid: bool[] = [];
let next: i32[] = [0, 0, 0, 0];
let dirs: i32[][] = [[1, 0], [-1, 0], [0, -1], [0, 1]];
let gh: i32 = 0;
let gw: i32 = 0;
let blen: i32 = 0;

function walk(y: i32, x: i32, count: i32): i32 {
  if (!y || y == gh || !x || x == gw) {
    return count + 1;
  }

  const t = y * (gw + 1) + x;
  grid[t] = true;
  grid[blen - t] = true;

  for (let i = 0; i < 4; i++) {
    if (!grid[t + next[i]]) {
      count = walk(y + dirs[i][0], x + dirs[i][1], count);
    }
  }

  grid[t] = false;
  grid[blen - t] = false;
  return count;
}

function cutIt(h0: i32, w0: i32): i32 {
  let h = h0;
  let w = w0;
  if (h % 2) { const s = h; h = w; w = s; }
  if (h % 2) return 0;
  if (w == 1) return 1;
  gh = h;
  gw = w;
  let count: i32 = 0;

  next[0] = w + 1;
  next[1] = -w - 1;
  next[2] = -1;
  next[3] = 1;
  blen = (h + 1) * (w + 1) - 1;
  grid = new Array<bool>(blen + 1);
  for (let i = 0; i <= blen; i++) grid[i] = false;

  const t = (h / 2) * (w + 1) + (w / 2);
  if (w % 2) {
    grid[t] = true;
    grid[t + 1] = true;
    count = walk(h / 2, w / 2 - 1, count);
    const res = count;
    count = 0;
    count = walk(h / 2 - 1, w / 2, count);
    return res + count * 2;
  } else {
    grid[t] = true;
    count = walk(h / 2, w / 2 - 1, count);
    if (h == w) {
      return count * 2;
    }
    count = walk(h / 2 - 1, w / 2, count);
    return count;
  }
}

for (let w = 1; w < 10; w++) {
  for (let h = 1; h <= w; h++) {
    if (!((w * h) % 2)) {
      console.log(`${w} x ${h}: ${cutIt(w, h)}`);
    }
  }
}
