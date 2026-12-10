// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Transliterated from main_java.java (Rosetta Code has no Dart solution; Dart's core has no SHA-256). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';

const List<int> kk = [
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

const int mask = 0xffffffff;

int rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & mask;
int ch(int x, int y, int z) => (x & y) ^ (~x & mask & z);
int maj(int x, int y, int z) => (x & y) ^ (x & z) ^ (y & z);

int sigma(int group, int x) {
  switch (group) {
    case 0:
      return rotr(x, 2) ^ rotr(x, 13) ^ rotr(x, 22);
    case 1:
      return rotr(x, 6) ^ rotr(x, 11) ^ rotr(x, 25);
    case 2:
      return rotr(x, 7) ^ rotr(x, 18) ^ (x >> 3);
    case 3:
      return rotr(x, 17) ^ rotr(x, 19) ^ (x >> 10);
    default:
      throw StateError('Unexpected argument for sigma: $group');
  }
}

List<int> addPadding(String message) {
  final bytes = List<int>.from(utf8.encode(message));
  final bitLength = bytes.length * 8;
  bytes.add(0x80);
  while (bytes.length % 64 != 56) {
    bytes.add(0);
  }
  for (var i = 7; i >= 0; i--) {
    bytes.add((bitLength >> (8 * i)) & 0xff);
  }
  return bytes;
}

String messageDigest(String message) {
  final hash = [0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19];
  final bytes = addPadding(message);
  for (var i = 0; i < bytes.length ~/ 64; i++) {
    final words = List<int>.filled(64, 0);
    for (var j = 0; j < 64; j++) {
      words[j ~/ 4] |= bytes[i * 64 + j] << ((3 - j % 4) * 8);
    }
    for (var j = 16; j < 64; j++) {
      words[j] = (sigma(3, words[j - 2]) + words[j - 7] + sigma(2, words[j - 15]) + words[j - 16]) & mask;
    }
    var a = hash[0], b = hash[1], c = hash[2], d = hash[3];
    var e = hash[4], f = hash[5], g = hash[6], h = hash[7];
    for (var j = 0; j < 64; j++) {
      final t = (h + sigma(1, e) + ch(e, f, g) + kk[j] + words[j]) & mask;
      final tt = (sigma(0, a) + maj(a, b, c)) & mask;
      h = g;
      g = f;
      f = e;
      e = (d + t) & mask;
      d = c;
      c = b;
      b = a;
      a = (t + tt) & mask;
    }
    hash[0] = (hash[0] + a) & mask;
    hash[1] = (hash[1] + b) & mask;
    hash[2] = (hash[2] + c) & mask;
    hash[3] = (hash[3] + d) & mask;
    hash[4] = (hash[4] + e) & mask;
    hash[5] = (hash[5] + f) & mask;
    hash[6] = (hash[6] + g) & mask;
    hash[7] = (hash[7] + h) & mask;
  }
  return hash.map((v) => v.toRadixString(16).padLeft(8, '0')).join();
}

void main() {
  print(messageDigest('Rosetta code'));
}
