// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); SHA-1 is hand-written here (after main_c.c) because there is no Web Crypto under WASI. Task text: GFDL 1.3. See ATTRIBUTION.md.
function rotl(x: u32, n: i32): u32 {
  return (x << n) | (x >> (32 - n));
}

function sha1(msg: Uint8Array): Uint8Array {
  const len = msg.length;
  const total = ((len + 9 + 63) / 64) * 64;
  const bytes = new Uint8Array(total);
  for (let i = 0; i < len; i++) bytes[i] = msg[i];
  bytes[len] = 0x80;
  const bits: u64 = (len as u64) * 8;
  for (let i = 0; i < 8; i++) bytes[total - 1 - i] = ((bits >> (8 * i)) & 0xff) as u8;

  let h0: u32 = 0x67452301;
  let h1: u32 = 0xefcdab89;
  let h2: u32 = 0x98badcfe;
  let h3: u32 = 0x10325476;
  let h4: u32 = 0xc3d2e1f0;
  const w = new Uint32Array(80);
  for (let blk = 0; blk < total / 64; blk++) {
    for (let j = 0; j < 16; j++) {
      const p = blk * 64 + j * 4;
      w[j] = ((bytes[p] as u32) << 24) | ((bytes[p + 1] as u32) << 16) | ((bytes[p + 2] as u32) << 8) | (bytes[p + 3] as u32);
    }
    for (let j = 16; j < 80; j++) w[j] = rotl(w[j - 3] ^ w[j - 8] ^ w[j - 14] ^ w[j - 16], 1);

    let a = h0, b = h1, c = h2, d = h3, e = h4;
    for (let j = 0; j < 80; j++) {
      let f: u32, k: u32;
      if (j < 20) {
        f = (b & c) | (~b & d);
        k = 0x5a827999;
      } else if (j < 40) {
        f = b ^ c ^ d;
        k = 0x6ed9eba1;
      } else if (j < 60) {
        f = (b & c) | (b & d) | (c & d);
        k = 0x8f1bbcdc;
      } else {
        f = b ^ c ^ d;
        k = 0xca62c1d6;
      }
      const temp: u32 = rotl(a, 5) + f + e + k + w[j];
      e = d;
      d = c;
      c = rotl(b, 30);
      b = a;
      a = temp;
    }
    h0 += a;
    h1 += b;
    h2 += c;
    h3 += d;
    h4 += e;
  }
  const state: u32[] = [h0, h1, h2, h3, h4];
  const out = new Uint8Array(20);
  for (let i = 0; i < 20; i++) out[i] = ((state[i / 4] >> (24 - (i % 4) * 8)) & 0xff) as u8;
  return out;
}

const data = Uint8Array.wrap(String.UTF8.encode("Ars longa, vita brevis"));
const digest = sha1(data);
const hex = "0123456789abcdef";
let s = "";
for (let i = 0; i < digest.length; i++) {
  s += hex.charAt(digest[i] >> 4) + hex.charAt(digest[i] & 15);
}
console.log(s);
