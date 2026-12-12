// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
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

function sortedKey(word: string): string {
  const codes = new Array<i32>(word.length);
  for (let i = 0; i < word.length; i++) codes[i] = word.charCodeAt(i);
  codes.sort((a: i32, b: i32): i32 => a - b);
  let key = "";
  for (let i = 0; i < codes.length; i++) key += String.fromCharCode(codes[i]);
  return key;
}

function isDeranged(w1: string, w2: string): bool {
  for (let c = 0; c < w1.length; c++) {
    if (w1.charCodeAt(c) == w2.charCodeAt(c)) return false;
  }
  return true;
}

const wordList: string[] = readTextFile("unixdict.txt").split("\n");
const anagrams = new Map<string, string[]>();
const keys: string[] = [];
for (let i = 0; i < wordList.length; i++) {
  const word = wordList[i].trim();
  if (word.length == 0) continue;
  const key = sortedKey(word);
  if (!anagrams.has(key)) {
    anagrams.set(key, []);
    keys.push(key);
  }
  anagrams.get(key).push(word);
}

let best1 = "";
let best2 = "";
let bestLen: i32 = 0;
for (let k = 0; k < keys.length; k++) {
  const anas = anagrams.get(keys[k]);
  for (let a = 0; a < anas.length; a++) {
    for (let b = a + 1; b < anas.length; b++) {
      if (anas[a].length > bestLen && isDeranged(anas[a], anas[b])) {
        bestLen = anas[a].length;
        best1 = anas[a];
        best2 = anas[b];
      }
    }
  }
}

console.log(best1 + " " + best2);
