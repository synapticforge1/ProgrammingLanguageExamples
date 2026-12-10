// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py. Dart's standard library has no SHA-256 (it is in the crypto package), so it is
// written by hand (one block per message).
import 'dart:convert';

const List<int> K = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
];

int rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;

// SHA-256 of a message of at most 55 bytes (a single 64-byte block).
List<int> sha256(List<int> msg) {
  final blk = List<int>.filled(64, 0);
  final w = List<int>.filled(64, 0);
  var h = <int>[0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19];
  for (var i = 0; i < msg.length; i++) {
    blk[i] = msg[i];
  }
  blk[msg.length] = 0x80;
  final bits = msg.length * 8;
  for (var i = 0; i < 8; i++) {
    blk[63 - i] = (bits >> (8 * i)) & 0xff;
  }

  for (var i = 0; i < 16; i++) {
    w[i] = (blk[4 * i] << 24) | (blk[4 * i + 1] << 16) | (blk[4 * i + 2] << 8) | blk[4 * i + 3];
  }
  for (var i = 16; i < 64; i++) {
    final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
    final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
    w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
  }
  var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
  for (var i = 0; i < 64; i++) {
    final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
    final ch = (e & f) ^ ((~e & 0xffffffff) & g);
    final t1 = (hh + s1 + ch + K[i] + w[i]) & 0xffffffff;
    final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
    final maj = (a & b) ^ (a & c) ^ (b & c);
    final t2 = (s0 + maj) & 0xffffffff;
    hh = g;
    g = f;
    f = e;
    e = (d + t1) & 0xffffffff;
    d = c;
    c = b;
    b = a;
    a = (t1 + t2) & 0xffffffff;
  }
  final v = [a, b, c, d, e, f, g, hh];
  final out = List<int>.filled(32, 0);
  for (var i = 0; i < 8; i++) {
    final x = (h[i] + v[i]) & 0xffffffff;
    out[4 * i] = x >> 24;
    out[4 * i + 1] = (x >> 16) & 0xff;
    out[4 * i + 2] = (x >> 8) & 0xff;
    out[4 * i + 3] = x & 0xff;
  }
  return out;
}

String toHex(List<int> d) => d.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

int? mine(String text, String difficulty, int startNonce, int stepBy, int limit) {
  var nonce = startNonce;
  while (nonce < limit) {
    // Create the input string: "Rosetta code" + nonce
    final input = '$text$nonce';

    // Double SHA-256: the second hash is of the raw bytes of the first
    final firstPass = sha256(utf8.encode(input));
    final finalHash = toHex(sha256(firstPass));

    if (finalHash.startsWith(difficulty)) {
      return nonce;
    }

    nonce += stepBy;
  }
  return null;
}

void main() {
  const text = 'Rosetta code';
  const difficulty = '000000';
  const rangeLimit = 13000000;

  // PASS 1: EVEN
  print('Starting PASS 1: Even numbers only...');
  var result = mine(text, difficulty, 0, 2, rangeLimit);
  if (result != null) {
    print('Success! Found in Even Pass. Nonce: $result');
    return;
  }

  // PASS 2: ODD
  print('Even Pass failed. Starting PASS 2: Odd numbers only...');
  result = mine(text, difficulty, 1, 2, rangeLimit);
  if (result != null) {
    print('Success! Found in Odd Pass. Nonce: $result');
    return;
  }

  print('No hash found within the range 0-$rangeLimit');
}
