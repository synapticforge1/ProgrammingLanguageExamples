// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single-threaded (WASI has no threads) and the SHA-256 is hand-written (one block, as in main_c.c).

const hashes: string[] = [
  "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
  "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
  "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
];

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

const w: StaticArray<u32> = new StaticArray<u32>(64);
const digest: StaticArray<u32> = new StaticArray<u32>(8);

// SHA-256 of a 5-byte message: the padded message is a single 64-byte block.
function sha256of5(m0: u32, m1: u32, m2: u32, m3: u32, m4: u32): void {
  for (let i = 0; i < 16; i++) unchecked((w[i] = 0));
  unchecked((w[0] = (m0 << 24) | (m1 << 16) | (m2 << 8) | m3));
  unchecked((w[1] = (m4 << 24) | (0x80 << 16)));
  unchecked((w[15] = 40)); // message length in bits
  for (let i = 16; i < 64; i++) {
    const x = unchecked(w[i - 15]);
    const y = unchecked(w[i - 2]);
    const s0 = rotr<u32>(x, 7) ^ rotr<u32>(x, 18) ^ (x >>> 3);
    const s1 = rotr<u32>(y, 17) ^ rotr<u32>(y, 19) ^ (y >>> 10);
    unchecked((w[i] = w[i - 16] + s0 + w[i - 7] + s1));
  }
  let a: u32 = 0x6a09e667, b: u32 = 0xbb67ae85, c: u32 = 0x3c6ef372, d: u32 = 0xa54ff53a;
  let e: u32 = 0x510e527f, f: u32 = 0x9b05688c, g: u32 = 0x1f83d9ab, h: u32 = 0x5be0cd19;
  for (let i = 0; i < 64; i++) {
    const t1: u32 = h + (rotr<u32>(e, 6) ^ rotr<u32>(e, 11) ^ rotr<u32>(e, 25)) + ((e & f) ^ (~e & g)) + unchecked(K[i]) + unchecked(w[i]);
    const t2: u32 = (rotr<u32>(a, 2) ^ rotr<u32>(a, 13) ^ rotr<u32>(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
  }
  unchecked((digest[0] = a + 0x6a09e667)); unchecked((digest[1] = b + 0xbb67ae85));
  unchecked((digest[2] = c + 0x3c6ef372)); unchecked((digest[3] = d + 0xa54ff53a));
  unchecked((digest[4] = e + 0x510e527f)); unchecked((digest[5] = f + 0x9b05688c));
  unchecked((digest[6] = g + 0x1f83d9ab)); unchecked((digest[7] = h + 0x5be0cd19));
}

// targets[t * 8 + i] is word i of hash t.
const targets: StaticArray<u32> = new StaticArray<u32>(24);
for (let t = 0; t < 3; t++) {
  for (let i = 0; i < 8; i++) {
    targets[t * 8 + i] = U32.parseInt(hashes[t].substr(i * 8, 8), 16);
  }
}

const found: string[] = ["", "", ""];

for (let a: u32 = 97; a <= 122; a++) {
  for (let b: u32 = 97; b <= 122; b++) {
    for (let c: u32 = 97; c <= 122; c++) {
      for (let d: u32 = 97; d <= 122; d++) {
        for (let e: u32 = 97; e <= 122; e++) {
          sha256of5(a, b, c, d, e);
          const d0 = unchecked(digest[0]);
          for (let t = 0; t < 3; t++) {
            if (d0 == unchecked(targets[t * 8])) {
              let same = true;
              for (let i = 1; i < 8; i++) {
                if (unchecked(digest[i]) != unchecked(targets[t * 8 + i])) same = false;
              }
              if (same) found[t] = String.fromCharCodes([<i32>a, <i32>b, <i32>c, <i32>d, <i32>e]);
            }
          }
        }
      }
    }
  }
}

// Print in the task's hash order.
for (let t = 0; t < 3; t++) {
  if (found[t].length > 0) console.log(found[t] + " => " + hashes[t]);
}
