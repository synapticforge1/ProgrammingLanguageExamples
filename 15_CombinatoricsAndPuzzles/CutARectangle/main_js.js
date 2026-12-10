// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let grid;
let w = 0, h = 0, len = 0, cnt = 0;
const next = [0, 0, 0, 0];
const dir = [[0, -1], [-1, 0], [0, 1], [1, 0]];

function walk(y, x) {
  if (!y || y === h || !x || x === w) {
    cnt += 2;
    return;
  }

  const t = y * (w + 1) + x;
  grid[t]++, grid[len - t]++;

  for (let i = 0; i < 4; i++)
    if (!grid[t + next[i]])
      walk(y + dir[i][0], x + dir[i][1]);

  grid[t]--, grid[len - t]--;
}

function solve(hh, ww, recur) {
  h = hh, w = ww;

  if (h & 1) [h, w] = [w, h];
  if (h & 1) return 0;
  if (w === 1) return 1;
  if (w === 2) return h;
  if (h === 2) return w;

  const cy = h >> 1, cx = w >> 1;

  len = (h + 1) * (w + 1);
  grid = new Uint8Array(len--);

  next[0] = -1;
  next[1] = -w - 1;
  next[2] = 1;
  next[3] = w + 1;

  if (recur) cnt = 0;
  for (let x = cx + 1; x < w; x++) {
    const t = cy * (w + 1) + x;
    grid[t] = 1;
    grid[len - t] = 1;
    walk(cy - 1, x);
  }
  cnt++;

  if (h === w)
    cnt *= 2;
  else if (!(w & 1) && recur)
    solve(w, h, false);

  return cnt;
}

for (let y = 1; y <= 9; y++)
  for (let x = 1; x <= y; x++)
    if (!(x & 1) || !(y & 1))
      console.log(`${y} x ${x}: ${solve(y, x, true)}`);
