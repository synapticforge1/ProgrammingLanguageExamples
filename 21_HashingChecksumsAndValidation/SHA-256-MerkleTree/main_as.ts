// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); SHA-256 is hand-written (after main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

const K: StaticArray<u32> = [
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

function compress(h: StaticArray<u32>, p: Uint8Array, off: i32): void {
  const w = new StaticArray<u32>(64);
  for (let i = 0; i < 16; i++) {
    const o = off + 4 * i;
    w[i] = ((<u32>p[o]) << 24) | ((<u32>p[o + 1]) << 16) | ((<u32>p[o + 2]) << 8) | (<u32>p[o + 3]);
  }
  for (let i = 16; i < 64; i++) {
    const a = w[i - 15];
    const b = w[i - 2];
    const s0 = rotr(a, 7) ^ rotr(a, 18) ^ (a >>> 3);
    const s1 = rotr(b, 17) ^ rotr(b, 19) ^ (b >>> 10);
    w[i] = w[i - 16] + s0 + w[i - 7] + s1;
  }
  let a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
  for (let i = 0; i < 64; i++) {
    const t1: u32 = hh + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ (~e & g)) + K[i] + w[i];
    const t2: u32 = (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
  }
  h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
}

function rotr(x: u32, n: u32): u32 {
  return (x >>> n) | (x << (32 - n));
}

// One-shot SHA-256 of data[start, start + len).
function sha256(data: Uint8Array, start: i32, len: i32): Uint8Array {
  const h = new StaticArray<u32>(8);
  h[0] = 0x6a09e667; h[1] = 0xbb67ae85; h[2] = 0x3c6ef372; h[3] = 0xa54ff53a;
  h[4] = 0x510e527f; h[5] = 0x9b05688c; h[6] = 0x1f83d9ab; h[7] = 0x5be0cd19;
  const full = len / 64;
  for (let i = 0; i < full; i++) compress(h, data, start + 64 * i);
  const rest = len - 64 * full;
  const tailLen = rest < 56 ? 64 : 128;
  const tail = new Uint8Array(tailLen);
  for (let i = 0; i < rest; i++) tail[i] = data[start + 64 * full + i];
  tail[rest] = 0x80;
  const bits: u64 = <u64>len * 8;
  for (let i = 0; i < 8; i++) tail[tailLen - 1 - i] = <u8>(bits >> (8 * <u64>i));
  for (let i = 0; i < tailLen; i += 64) compress(h, tail, i);
  const out = new Uint8Array(32);
  for (let i = 0; i < 8; i++) {
    out[4 * i] = <u8>(h[i] >>> 24);
    out[4 * i + 1] = <u8>(h[i] >>> 16);
    out[4 * i + 2] = <u8>(h[i] >>> 8);
    out[4 * i + 3] = <u8>h[i];
  }
  return out;
}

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

const blockSize: i32 = 1024;
const data = readBytes("title.png");
const hashes: Uint8Array[] = [];
for (let pos = 0; pos < data.length; pos += blockSize) {
  const n = min(blockSize, data.length - pos);
  hashes.push(sha256(data, pos, n));
}
let length = hashes.length;
if (length > 0) {
  while (length > 1) {
    let j = 0;
    for (let i = 0; i < length; i += 2, j++) {
      if (i + 1 < length) {
        const pair = new Uint8Array(64);
        pair.set(hashes[i], 0);
        pair.set(hashes[i + 1], 32);
        hashes[j] = sha256(pair, 0, 64);
      } else {
        hashes[j] = hashes[i];
      }
    }
    length = j;
  }
  const hex = "0123456789abcdef";
  let s = "";
  const d = hashes[0];
  for (let i = 0; i < 32; i++) s += hex.charAt(d[i] >> 4) + hex.charAt(d[i] & 15);
  console.log(s);
}
