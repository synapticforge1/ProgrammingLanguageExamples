// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI, as raw bytes.
function readBytes(name: string): Uint8Array {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return new Uint8Array(0);
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let all = new Uint8Array(0);
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    const next = new Uint8Array(all.length + <i32>n);
    next.set(all);
    next.set(Uint8Array.wrap(buf, 0, <i32>n), all.length);
    all = next;
  }
  fd_close(fd);
  return all;
}

const counts = new Array<i32>(26).fill(0);
const data = readBytes("rsc/unixdict.txt");

for (let i = 0; i < data.length; i++) {
  let c: i32 = data[i];
  if (c >= 65 && c <= 90) c += 32;
  if (c >= 97 && c <= 122) counts[c - 97]++;
}

for (let i = 0; i < 26; i++) {
  console.log(String.fromCharCode(97 + i) + "=" + counts[i].toString());
}
