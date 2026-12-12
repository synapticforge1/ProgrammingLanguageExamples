// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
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

// Returns n when every character of the word is used exactly n times, else 0
function isogramLevel(word: string): i32 {
  const w = word.toLowerCase();
  if (w.length == 0) return 0;
  let n: i32 = 0;
  for (let i = 0; i < w.length; i++) {
    let c: i32 = 0;
    for (let j = 0; j < w.length; j++) {
      if (w.charCodeAt(j) == w.charCodeAt(i)) c++;
    }
    if (n == 0) n = c;
    else if (c != n) return 0;
  }
  return n;
}

// Longest first, then alphabetical (insertion sort)
function sortWords(v: string[]): void {
  for (let i = 1; i < v.length; i++) {
    const x = v[i];
    let j = i;
    while (j > 0 && (x.length > v[j - 1].length || (x.length == v[j - 1].length && x < v[j - 1]))) {
      v[j] = v[j - 1];
      j--;
    }
    v[j] = x;
  }
}

// Python-style list: ['a', 'b']
function pyList(v: string[]): string {
  let s = "[";
  for (let i = 0; i < v.length; i++) {
    if (i > 0) s += ", ";
    s += "'" + v[i] + "'";
  }
  return s + "]";
}

const words: string[] = readTextFile("rsc/unixdict.txt").split("\n");
const levels: i32[] = [];
const levelWords: string[] = [];
let maxLevel: i32 = 0;
for (let i = 0; i < words.length; i++) {
  const word = words[i].trim();
  if (word.length == 0) continue;
  const n = isogramLevel(word);
  if (n > 0) {
    levels.push(n);
    levelWords.push(word);
    if (n > maxLevel) maxLevel = n;
  }
}

// One line per n, from the largest n down
for (let k = maxLevel; k > 1; k--) {
  const group: string[] = [];
  for (let i = 0; i < levels.length; i++) {
    if (levels[i] == k) group.push(levelWords[i]);
  }
  if (group.length == 0) continue;
  sortWords(group);
  console.log("(" + group.length.toString() + ") " + k.toString() + "-isograms: " + pyList(group));
}

const minChars = 10;
const large: string[] = [];
for (let i = 0; i < levels.length; i++) {
  if (levels[i] == 1 && levelWords[i].length > minChars) large.push(levelWords[i]);
}
sortWords(large);
console.log("\n(" + large.length.toString() + ") heterograms with more than " + minChars.toString() + " chars:");
console.log(pyList(large));
