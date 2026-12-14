// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_c.c. AssemblyScript has no SHA-1 in its standard library, so it is written by hand (one block per message). Single-threaded (WASI has no threads).

function rol(x: u32, n: u32): u32 {
  return (x << n) | (x >>> (32 - n));
}

// SHA-1 of a message shorter than 56 bytes (a single 64-byte block).
function sha1(msg: Uint8Array): Uint8Array {
  const block = new Uint8Array(64);
  for (let i = 0; i < msg.length; i++) block[i] = msg[i];
  block[msg.length] = 0x80;
  const bits: u64 = <u64>msg.length * 8;
  for (let i = 0; i < 8; i++) block[63 - i] = <u8>(bits >> (8 * <u64>i));
  const w = new StaticArray<u32>(80);
  for (let i = 0; i < 16; i++) {
    w[i] = ((<u32>block[4 * i]) << 24) | ((<u32>block[4 * i + 1]) << 16) | ((<u32>block[4 * i + 2]) << 8) | (<u32>block[4 * i + 3]);
  }
  for (let i = 16; i < 80; i++) w[i] = rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
  const h0: u32 = 0x67452301, h1: u32 = 0xEFCDAB89, h2: u32 = 0x98BADCFE, h3: u32 = 0x10325476, h4: u32 = 0xC3D2E1F0;
  let a = h0, b = h1, c = h2, d = h3, e = h4;
  for (let i = 0; i < 80; i++) {
    let f: u32, k: u32;
    if (i < 20) { f = (b & c) | (~b & d); k = 0x5A827999; }
    else if (i < 40) { f = b ^ c ^ d; k = 0x6ED9EBA1; }
    else if (i < 60) { f = (b & c) | (b & d) | (c & d); k = 0x8F1BBCDC; }
    else { f = b ^ c ^ d; k = 0xCA62C1D6; }
    const t: u32 = rol(a, 5) + f + e + k + w[i];
    e = d; d = c; c = rol(b, 30); b = a; a = t;
  }
  const h = new StaticArray<u32>(5);
  h[0] = h0 + a; h[1] = h1 + b; h[2] = h2 + c; h[3] = h3 + d; h[4] = h4 + e;
  const out = new Uint8Array(20);
  for (let i = 0; i < 20; i++) out[i] = <u8>(h[i / 4] >>> (24 - 8 * <u32>(i % 4)));
  return out;
}

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
function sha1Xor(data: Uint8Array, key: string): Uint8Array {
  const mask = sha1(Uint8Array.wrap(String.UTF8.encode(key)));
  const out = new Uint8Array(data.length);
  for (let i = 0; i < data.length; i++) out[i] = data[i] ^ mask[i % 20];
  return out;
}

const text = "Default Secret Message";
const key = "standard-key";
const enc = sha1Xor(Uint8Array.wrap(String.UTF8.encode(text)), key);
const dec = sha1Xor(enc, key);
const digits = "0123456789abcdef";
let hex = "";
for (let i = 0; i < enc.length; i++) hex += digits.charAt(enc[i] >> 4) + digits.charAt(enc[i] & 15);
console.log("Message:   " + text);
console.log("Encrypted: " + hex);
console.log("Decrypted: " + String.UTF8.decode(dec.buffer));
