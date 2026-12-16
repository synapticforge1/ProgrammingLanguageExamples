// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI has no stdin here, so the input instruction stores -1 (end of input).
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

function subleq(a: i32[]): string {
  let out = "";
  let i = 0;
  while (i >= 0) {
    if (a[i] == -1) {
      a[a[i + 1]] = -1;
    } else if (a[i + 1] == -1) {
      out += String.fromCharCode(a[a[i]]);
    } else {
      a[a[i + 1]] -= a[a[i]];
      if (a[a[i + 1]] <= 0) {
        i = a[i + 2];
        continue;
      }
    }
    i += 3;
  }
  return out;
}

// subleqCode.txt: the number of words, then the words
const words: string[] = readTextFile("subleqCode.txt").trim().split("\n").join(" ").split(" ");
const memory2: i32[] = [];
for (let k = 1; k < words.length; k++) {
  if (words[k].length > 0) memory2.push(I32.parseInt(words[k]));
}
process.stdout.write(subleq(memory2));
