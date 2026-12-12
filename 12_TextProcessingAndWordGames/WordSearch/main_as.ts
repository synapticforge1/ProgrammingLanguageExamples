// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI.
function readTextFile(name: string): string {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return "";
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let text = "";
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    text += String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
  }
  fd_close(fd);
  return text;
}

// The eight directions as (dc, dr): (1,0) (0,1) (1,1) (1,-1) (-1,0) (0,-1) (-1,-1) (-1,1)
const DC: i32[] = [1, 0, 1, 1, -1, 0, -1, -1];
const DR: i32[] = [0, 1, 1, -1, 0, -1, -1, 1];
const N_ROWS: i32 = 10;
const N_COLS: i32 = 10;
const GRID_SIZE: i32 = N_ROWS * N_COLS;
const MIN_WORDS: i32 = 25;

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
let state: u32 = 12345;

// Next pseudo-random integer in 0..n-1.
function rnd(n: i32): i32 {
  state = state * 1664525 + 1013904223;
  return <i32>((state >>> 8) % <u32>n);
}

function shuffle(a: string[]): void {
  for (let i = a.length - 1; i > 0; i--) {
    const j = rnd(i + 1);
    const t = a[i];
    a[i] = a[j];
    a[j] = t;
  }
}

class Grid {
  numAttempts: i32 = 0;
  cells: Array<i32> = new Array<i32>(GRID_SIZE); // character codes, row-major
  solutions: string[] = [];
  constructor() {
    for (let i = 0; i < GRID_SIZE; i++) this.cells[i] = 32;
  }
}

function readWords(filename: string): string[] {
  const lines = readTextFile(filename).split("\n");
  const words: string[] = [];
  for (let i = 0; i < lines.length; i++) {
    const w = lines[i].trim().toLowerCase();
    if (w.length < 3 || w.length > N_COLS) continue;
    let ok = true;
    for (let j = 0; j < w.length; j++) {
      const ch = w.charCodeAt(j);
      if (ch < 97 || ch > 122) { ok = false; break; }
    }
    if (ok) words.push(w);
  }
  return words;
}

function placeMessage(grid: Grid, msg: string): i32 {
  const clean: i32[] = [];
  const up = msg.toUpperCase();
  for (let i = 0; i < up.length; i++) {
    const ch = up.charCodeAt(i);
    if (ch >= 65 && ch <= 90) clean.push(ch);
  }
  const m = clean.length;
  if (m > 0 && m < GRID_SIZE) {
    const gapSize = GRID_SIZE / m;
    for (let i = 0; i < m; i++) {
      const pos = i * gapSize + rnd(gapSize + 1);
      grid.cells[pos] = clean[i]; // pos = row * N_COLS + col
    }
    return m;
  }
  return 0;
}

function padEnd10(s: string): string {
  let r = s;
  while (r.length < 10) r += " ";
  return r;
}

function tryLocation(grid: Grid, word: string, direction: i32, pos: i32): i32 {
  const r = pos / N_COLS;
  const c = pos % N_COLS;
  const length = word.length;
  const dc = DC[direction];
  const dr = DR[direction];

  // check bounds
  if ((dc == 1 && (length + c) > N_COLS) ||
      (dc == -1 && (length - 1) > c) ||
      (dr == 1 && (length + r) > N_ROWS) ||
      (dr == -1 && (length - 1) > r)) {
    return 0;
  }

  let rr = r;
  let cc = c;
  let overlaps = 0;
  for (let i = 0; i < length; i++) {
    const cell = grid.cells[rr * N_COLS + cc];
    if (cell != 32 && cell != word.charCodeAt(i)) return 0;
    cc += dc;
    rr += dr;
  }

  rr = r;
  cc = c;
  for (let i = 0; i < length; i++) {
    if (grid.cells[rr * N_COLS + cc] == word.charCodeAt(i)) {
      overlaps++;
    } else {
      grid.cells[rr * N_COLS + cc] = word.charCodeAt(i);
    }
    if (i < length - 1) { cc += dc; rr += dr; }
  }

  const placed = length - overlaps;
  if (placed > 0) {
    grid.solutions.push(padEnd10(word) + " (" + c.toString() + "," + r.toString() + ")(" + cc.toString() + "," + rr.toString() + ")");
  }
  return placed;
}

function tryPlaceWord(grid: Grid, word: string): i32 {
  const randDir = rnd(8);
  const randPos = rnd(GRID_SIZE);
  for (let d = 0; d < 8; d++) {
    const direction = (d + randDir) % 8;
    for (let p = 0; p < GRID_SIZE; p++) {
      const pos = (p + randPos) % GRID_SIZE;
      const placed = tryLocation(grid, word, direction, pos);
      if (placed > 0) return placed;
    }
  }
  return 0;
}

function printResult(grid: Grid | null): void {
  if (grid == null || grid.numAttempts == 0) {
    console.log("No grid to display");
    return;
  }
  const size = grid.solutions.length;
  console.log("Attempts: " + grid.numAttempts.toString());
  console.log("Number of words: " + size.toString());
  console.log("\n     0  1  2  3  4  5  6  7  8  9\n");
  for (let r = 0; r < N_ROWS; r++) {
    let line = r.toString() + "   ";
    for (let c = 0; c < N_COLS; c++) {
      line += " " + String.fromCharCode(grid.cells[r * N_COLS + c]) + " ";
    }
    console.log(line);
  }
  console.log("");
  for (let i = 0; i + 1 < size; i += 2) {
    console.log(grid.solutions[i] + "   " + grid.solutions[i + 1]);
  }
  if (size % 2 == 1) console.log(grid.solutions[size - 1]);
}

function main(): void {
  const words = readWords("rsc/unixdict.txt");
  if (words.length == 0) return;

  let finalGrid: Grid | null = null;
  for (let attempt = 1; attempt <= 100; attempt++) {
    shuffle(words);
    const grid = new Grid();
    const msgLen = placeMessage(grid, "Rosetta Code");
    const target = GRID_SIZE - msgLen;

    let filled = 0;
    for (let k = 0; k < words.length; k++) {
      filled += tryPlaceWord(grid, words[k]);
      if (filled == target) {
        if (grid.solutions.length >= MIN_WORDS) {
          grid.numAttempts = attempt;
          finalGrid = grid;
        }
        break; // else: grid is full but we didn't pack enough words, start over
      }
    }
    if (finalGrid != null) break;
  }
  printResult(finalGrid);
}

main();
