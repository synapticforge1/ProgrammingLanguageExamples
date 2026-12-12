// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The MD5 is hand-written (AssemblyScript's standard library has no hash functions).

const S: i32[] = [7, 12, 17, 22, 5, 9, 14, 20, 4, 11, 16, 23, 6, 10, 15, 21];

function rol(v: u32, amt: i32): u32 {
  return (v << amt) | (v >> (32 - amt));
}

function md5(msg: string): u32[] {
  const data = Uint8Array.wrap(String.UTF8.encode(msg));
  const mlen = data.length;

  const k = new Array<u32>(64);
  for (let i = 0; i < 64; i++) {
    k[i] = <u32>(Math.abs(Math.sin(<f64>(i + 1))) * 4294967296.0);
  }

  const grps = 1 + (mlen + 8) / 64;
  const msg2 = new Uint8Array(64 * grps);
  for (let i = 0; i < mlen; i++) msg2[i] = data[i];
  msg2[mlen] = 0x80;
  const bits = <u64>mlen * 8;
  for (let i = 0; i < 8; i++) msg2[64 * grps - 8 + i] = <u8>(bits >> (8 * i));

  const h = new Array<u32>(4);
  h[0] = 0x67452301;
  h[1] = 0xefcdab89;
  h[2] = 0x98badcfe;
  h[3] = 0x10325476;

  const w = new Array<u32>(16);
  for (let grp = 0; grp < grps; grp++) {
    for (let i = 0; i < 16; i++) {
      const o = grp * 64 + i * 4;
      w[i] = <u32>msg2[o] | (<u32>msg2[o + 1] << 8) | (<u32>msg2[o + 2] << 16) | (<u32>msg2[o + 3] << 24);
    }
    let a = h[0];
    let b = h[1];
    let c = h[2];
    let d = h[3];
    for (let i = 0; i < 64; i++) {
      const p = i / 16;
      let f: u32;
      let g: i32;
      if (p == 0) {
        f = (b & c) | (~b & d);
        g = i;
      } else if (p == 1) {
        f = (d & b) | (~d & c);
        g = (5 * i + 1) % 16;
      } else if (p == 2) {
        f = b ^ c ^ d;
        g = (3 * i + 5) % 16;
      } else {
        f = c ^ (b | ~d);
        g = (7 * i) % 16;
      }
      const t = b + rol(a + f + k[i] + w[g], S[p * 4 + (i % 4)]);
      a = d;
      d = c;
      c = b;
      b = t;
    }
    h[0] += a;
    h[1] += b;
    h[2] += c;
    h[3] += d;
  }
  return h;
}

function hex2(v: u32): string {
  const digits = "0123456789abcdef";
  return digits.charAt(<i32>((v >> 4) & 15)) + digits.charAt(<i32>(v & 15));
}

const msg = "Hello, World!";
const d = md5(msg);
let hex = "";
for (let j = 0; j < 4; j++) {
  for (let i = 0; i < 4; i++) hex += hex2((d[j] >> (8 * i)) & 255);
}
console.log("Original Text: " + msg);
console.log("MD5 Hash:      " + hex);
