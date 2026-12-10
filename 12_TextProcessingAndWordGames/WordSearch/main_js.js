// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require("fs");

const DIRS = [[1, 0], [0, 1], [1, 1], [1, -1], [-1, 0], [0, -1], [-1, -1], [-1, 1]];
const N_ROWS = 10;
const N_COLS = 10;
const GRID_SIZE = N_ROWS * N_COLS;
const MIN_WORDS = 25;

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
let state = 12345;

// Next pseudo-random integer in 0..n-1.
function rnd(n) {
  state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
  return (state >>> 8) % n;
}

function shuffle(a) {
  for (let i = a.length - 1; i > 0; i--) {
    const j = rnd(i + 1);
    const t = a[i]; a[i] = a[j]; a[j] = t;
  }
}

class Grid {
  constructor() {
    this.numAttempts = 0;
    this.cells = Array.from({ length: N_ROWS }, () => Array(N_COLS).fill(" "));
    this.solutions = [];
  }
}

function readWords(filename) {
  const maxLen = Math.max(N_ROWS, N_COLS);
  return fs.readFileSync(filename, "utf8").split(/\r?\n/)
    .map((line) => line.trim().toLowerCase())
    .filter((s) => s.length >= 3 && s.length <= maxLen && /^[a-z]+$/.test(s));
}

function placeMessage(grid, msg) {
  const cleanMsg = msg.toUpperCase().replace(/[^A-Z]/g, "");
  if (cleanMsg.length === 0 || cleanMsg.length >= GRID_SIZE) return 0;
  const gapSize = Math.floor(GRID_SIZE / cleanMsg.length);
  for (let i = 0; i < cleanMsg.length; i++) {
    const pos = i * gapSize + rnd(gapSize + 1);
    grid.cells[Math.floor(pos / N_COLS)][pos % N_COLS] = cleanMsg[i];
  }
  return cleanMsg.length;
}

function tryLocation(grid, word, direction, pos) {
  const r = Math.floor(pos / N_COLS);
  const c = pos % N_COLS;
  const length = word.length;
  const [dc, dr] = DIRS[direction];

  // check bounds
  if ((dc === 1 && (length + c) > N_COLS) ||
      (dc === -1 && (length - 1) > c) ||
      (dr === 1 && (length + r) > N_ROWS) ||
      (dr === -1 && (length - 1) > r)) {
    return 0;
  }

  let rr = r, cc = c, overlaps = 0;
  // check cells
  for (let i = 0; i < length; i++) {
    const cell = grid.cells[rr][cc];
    if (cell !== " " && cell !== word[i]) return 0;
    cc += dc; rr += dr;
  }

  // place
  rr = r; cc = c;
  for (let i = 0; i < length; i++) {
    if (grid.cells[rr][cc] === word[i]) overlaps++;
    else grid.cells[rr][cc] = word[i];
    if (i < length - 1) { cc += dc; rr += dr; }
  }

  const placed = length - overlaps;
  if (placed > 0) grid.solutions.push(`${word.padEnd(10)} (${c},${r})(${cc},${rr})`);
  return placed;
}

function tryPlaceWord(grid, word) {
  const randDir = rnd(DIRS.length);
  const randPos = rnd(GRID_SIZE);
  for (let d = 0; d < DIRS.length; d++) {
    const direction = (d + randDir) % DIRS.length;
    for (let p = 0; p < GRID_SIZE; p++) {
      const pos = (p + randPos) % GRID_SIZE;
      const placed = tryLocation(grid, word, direction, pos);
      if (placed > 0) return placed;
    }
  }
  return 0;
}

function printResult(grid) {
  if (!grid || grid.numAttempts === 0) {
    console.log("No grid to display");
    return;
  }
  console.log(`Attempts: ${grid.numAttempts}`);
  console.log(`Number of words: ${grid.solutions.length}`);
  console.log("\n     0  1  2  3  4  5  6  7  8  9\n");
  grid.cells.forEach((row, i) => {
    console.log(`${i}   ${row.map((c) => ` ${c} `).join("")}`);
  });
  console.log("");
  for (let i = 0; i < grid.solutions.length; i += 2) {
    const line2 = grid.solutions[i + 1] ? `   ${grid.solutions[i + 1]}` : "";
    console.log(`${grid.solutions[i]}${line2}`);
  }
}

function main() {
  const words = readWords("rsc/unixdict.txt");
  let finalGrid = null;
  for (let attempt = 1; attempt <= 100 && !finalGrid; attempt++) {
    shuffle(words);
    const grid = new Grid();
    const msgLen = placeMessage(grid, "Rosetta Code");
    const target = GRID_SIZE - msgLen;
    let filled = 0;
    for (const word of words) {
      filled += tryPlaceWord(grid, word);
      if (filled === target) {
        if (grid.solutions.length >= MIN_WORDS) {
          grid.numAttempts = attempt;
          finalGrid = grid;
        }
        break;
      }
    }
  }
  printResult(finalGrid);
}

main();
