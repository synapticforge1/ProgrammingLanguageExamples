// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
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

function isOrdered(w: string): bool {
  for (let i = 1; i < w.length; i++) {
    if (w.charCodeAt(i - 1) > w.charCodeAt(i)) return false;
  }
  return true;
}

let maxLength: i32 = 0;
let result: string[] = [];

const words: string[] = readTextFile("rsc/unixdict.txt").split("\n");
for (let i = 0; i < words.length; i++) {
  const w = words[i].trim();
  if (w.length == 0) continue;
  if (!isOrdered(w)) continue;
  if (w.length > maxLength) {
    maxLength = w.length;
    result = [w];
  } else if (w.length == maxLength) {
    result.push(w);
  }
}

console.log(result.join("\n"));
