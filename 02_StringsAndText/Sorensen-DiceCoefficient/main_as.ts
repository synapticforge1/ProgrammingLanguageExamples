// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no toFixed: the six decimals come from integer arithmetic on 2*|A n B| / (|A| + |B|).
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

function add(m: Map<string, i32>, k: string): void {
  m.set(k, (m.has(k) ? m.get(k) : 0) + 1);
}

// convert a phrase into a count of bigram tokens of its words
function tokenizetext(txt: string): Map<string, i32> {
  const tokens = new Map<string, i32>();
  const words = txt.toLowerCase().split(" ");
  for (let w = 0; w < words.length; w++) {
    const wrd = words[w];
    if (wrd.length == 1) add(tokens, wrd);
    else for (let i = 0; i < wrd.length - 1; i++) add(tokens, wrd.substring(i, i + 2));
  }
  return tokens;
}

function total(m: Map<string, i32>): i64 {
  const vals = m.values();
  let s: i64 = 0;
  for (let i = 0; i < vals.length; i++) s += vals[i];
  return s;
}

let lastNum: i64 = 0; // 2 * |A n B| of the last call
let lastDen: i64 = 1; // |A| + |B| of the last call

// Sorenson-Dice similarity of multisets
function sorensonDice(bc1: Map<string, i32>, bc2: Map<string, i32>): f64 {
  const keys = bc1.keys();
  let inter: i64 = 0;
  for (let i = 0; i < keys.length; i++) {
    const k = keys[i];
    if (bc2.has(k)) inter += min(bc1.get(k), bc2.get(k));
  }
  lastNum = 2 * inter;
  lastDen = total(bc1) + total(bc2);
  return <f64>lastNum / <f64>lastDen;
}

// num/den with six decimals, rounded half up
function fixed6(num: i64, den: i64): string {
  const q: i64 = (num * 2000000 + den) / (2 * den);
  let frac = (q % 1000000).toString();
  while (frac.length < 6) frac = "0" + frac;
  return (q / 1000000).toString() + "." + frac;
}

const alltasks: string[] = readTextFile("tasklist_sorenson.txt").split("\n");
const taskbigrams: Map<string, i32>[] = [];
for (let i = 0; i < alltasks.length; i++) taskbigrams.push(tokenizetext(alltasks[i]));
const vals: f64[] = [];
const nums: i64[] = [];
const dens: i64[] = [];
for (let i = 0; i < alltasks.length; i++) { vals.push(0); nums.push(0); dens.push(1); }

const tests: string[] = ["Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"];
for (let t = 0; t < tests.length; t++) {
  const bt = tokenizetext(tests[t]);
  const idx: i32[] = [];
  for (let i = 0; i < alltasks.length; i++) {
    vals[i] = sorensonDice(bt, taskbigrams[i]);
    nums[i] = lastNum;
    dens[i] = lastDen;
    idx.push(i);
  }
  // value descending, ties by task text descending
  idx.sort((a: i32, b: i32): i32 => {
    if (vals[a] != vals[b]) return vals[a] > vals[b] ? -1 : 1;
    const ta = alltasks[a], tb = alltasks[b];
    return ta > tb ? -1 : ta < tb ? 1 : 0;
  });
  console.log("");
  console.log(tests[t] + ":");
  for (let r = 0; r < 5; r++) {
    const i = idx[r];
    console.log("  " + fixed6(nums[i], dens[i]) + "  " + alltasks[i]);
  }
}
