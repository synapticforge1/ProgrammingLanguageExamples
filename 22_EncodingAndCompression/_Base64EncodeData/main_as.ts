// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution); reads favicon.ico through WASI calls. Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

const ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

// Read a whole file as bytes from the preopened directory (fd 3) through WASI.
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
    const n = <i32>load<u32>(nreadPtr);
    if (n == 0) break;
    const bigger = new Uint8Array(all.length + n);
    bigger.set(all, 0);
    bigger.set(Uint8Array.wrap(buf, 0, n), all.length);
    all = bigger;
  }
  fd_close(fd);
  return all;
}

const data = readBytes("favicon.ico");
let out = "";
for (let i = 0; i < data.length; i += 3) {
  const n = min(3, data.length - i);
  let u: u32 = (<u32>data[i]) << 16;
  if (n > 1) u |= (<u32>data[i + 1]) << 8;
  if (n > 2) u |= <u32>data[i + 2];
  out += ALPHA.charAt(<i32>(u >>> 18));
  out += ALPHA.charAt(<i32>((u >>> 12) & 63));
  out += n < 2 ? "=" : ALPHA.charAt(<i32>((u >>> 6) & 63));
  out += n < 3 ? "=" : ALPHA.charAt(<i32>(u & 63));
}
console.log(out);
