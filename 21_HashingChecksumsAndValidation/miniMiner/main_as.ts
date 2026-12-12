// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_c.c. AssemblyScript has no SHA-256 in its standard library, so it is written by hand (one block per message). Single-threaded (WASI has no threads).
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

const blk = new StaticArray<u8>(64);
const w = new StaticArray<u32>(64);
const firstPass = new StaticArray<u8>(32);
const finalHash = new StaticArray<u8>(32);
const input = new StaticArray<u8>(64);

// SHA-256 of a message of at most 55 bytes (a single 64-byte block); writes 32 bytes to out.
function sha256(msg: StaticArray<u8>, len: i32, out: StaticArray<u8>): void {
  for (let i = 0; i < 64; i++) blk[i] = 0;
  for (let i = 0; i < len; i++) blk[i] = msg[i];
  blk[len] = 0x80;
  const bits: u64 = <u64>len * 8;
  for (let i = 0; i < 8; i++) blk[63 - i] = <u8>(bits >> (8 * <u64>i));

  for (let i = 0; i < 16; i++) {
    w[i] = (<u32>blk[4 * i] << 24) | (<u32>blk[4 * i + 1] << 16) | (<u32>blk[4 * i + 2] << 8) | <u32>blk[4 * i + 3];
  }
  for (let i = 16; i < 64; i++) {
    const x = w[i - 15];
    const y = w[i - 2];
    const s0 = rotr(x, 7) ^ rotr(x, 18) ^ (x >> 3);
    const s1 = rotr(y, 17) ^ rotr(y, 19) ^ (y >> 10);
    w[i] = w[i - 16] + s0 + w[i - 7] + s1;
  }
  let a: u32 = 0x6a09e667, b: u32 = 0xbb67ae85, c: u32 = 0x3c6ef372, d: u32 = 0xa54ff53a;
  let e: u32 = 0x510e527f, f: u32 = 0x9b05688c, g: u32 = 0x1f83d9ab, hh: u32 = 0x5be0cd19;
  for (let i = 0; i < 64; i++) {
    const S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
    const ch = (e & f) ^ (~e & g);
    const t1 = hh + S1 + ch + K[i] + w[i];
    const S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
    const maj = (a & b) ^ (a & c) ^ (b & c);
    const t2 = S0 + maj;
    hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
  }
  const h = new StaticArray<u32>(8);
  h[0] = 0x6a09e667 + a; h[1] = 0xbb67ae85 + b; h[2] = 0x3c6ef372 + c; h[3] = 0xa54ff53a + d;
  h[4] = 0x510e527f + e; h[5] = 0x9b05688c + f; h[6] = 0x1f83d9ab + g; h[7] = 0x5be0cd19 + hh;
  for (let i = 0; i < 8; i++) {
    out[4 * i] = <u8>(h[i] >> 24);
    out[4 * i + 1] = <u8>(h[i] >> 16);
    out[4 * i + 2] = <u8>(h[i] >> 8);
    out[4 * i + 3] = <u8>h[i];
  }
}

// Returns the first nonce >= startNonce (stepping by stepBy, below limit) whose double SHA-256 hex digest
// starts with difficulty, or -1.
function mine(text: string, difficulty: string, startNonce: i64, stepBy: i64, limit: i64): i64 {
  const num = new StaticArray<u8>(20);
  const tlen = text.length;
  for (let nonce = startNonce; nonce < limit; nonce += stepBy) {
    // Create the input string: "Rosetta code" + nonce
    let n = tlen;
    for (let i = 0; i < tlen; i++) input[i] = <u8>text.charCodeAt(i);
    let nd = 0;
    let v = nonce;
    if (v == 0) num[nd++] = 48;
    while (v > 0) {
      num[nd++] = <u8>(48 + v % 10);
      v /= 10;
    }
    while (nd > 0) input[n++] = num[--nd];

    // Double SHA-256: the second hash is of the raw bytes of the first
    sha256(input, n, firstPass);
    sha256(firstPass, 32, finalHash);

    // Compare the start of the hex digest with the difficulty string
    let ok = true;
    for (let i = 0; i < difficulty.length && ok; i++) {
      const nib: i32 = (i % 2 == 0) ? (<i32>finalHash[i / 2] >> 4) : (<i32>finalHash[i / 2] & 15);
      const hc: i32 = nib < 10 ? 48 + nib : 97 + nib - 10;
      if (hc != difficulty.charCodeAt(i)) ok = false;
    }
    if (ok) return nonce;
  }
  return -1;
}

const text = "Rosetta code";
const difficulty = "000000";
const rangeLimit: i64 = 13000000;

// PASS 1: EVEN
console.log("Starting PASS 1: Even numbers only...");
let result = mine(text, difficulty, 0, 2, rangeLimit);
if (result >= 0) {
  console.log("Success! Found in Even Pass. Nonce: " + result.toString());
} else {
  // PASS 2: ODD
  console.log("Even Pass failed. Starting PASS 2: Odd numbers only...");
  result = mine(text, difficulty, 1, 2, rangeLimit);
  if (result >= 0) {
    console.log("Success! Found in Odd Pass. Nonce: " + result.toString());
  } else {
    console.log("No hash found within the range 0-" + rangeLimit.toString());
  }
}
