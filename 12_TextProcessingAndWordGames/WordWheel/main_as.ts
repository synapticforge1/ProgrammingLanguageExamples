// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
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

// Character counts of a text, indexed by the low byte of each character code.
function getCounts(text: string): i32[] {
  const counts = new Array<i32>(256).fill(0);
  for (let i = 0; i < text.length; i++) {
    counts[text.charCodeAt(i) & 255]++;
  }
  return counts;
}

const chars = "ndeokgelw";
const mid = chars.charCodeAt(4);
const gridCount = getCounts(chars);
const words: string[] = readTextFile("rsc/unixdict.txt").split("\n");
const found: string[] = [];

for (let i = 0; i < words.length; i++) {
  const word = words[i].trim().toLowerCase();
  if (word.length < 3 || word.length > 9) continue;
  // Must contain the center letter
  if (!word.includes(String.fromCharCode(mid))) continue;
  // Must be constructible from the available grid letters
  const wordCount = getCounts(word);
  let ok = true;
  for (let c = 0; c < 256; c++) {
    if (wordCount[c] > gridCount[c]) {
      ok = false;
      break;
    }
  }
  if (ok) found.push(word);
}

console.log("Found " + found.length.toString() + " words:");
console.log(found.join("\n"));
