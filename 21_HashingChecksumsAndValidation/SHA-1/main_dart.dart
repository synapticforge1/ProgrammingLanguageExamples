// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';

int rotl(int x, int n) => ((x << n) | (x >> (32 - n))) & 0xffffffff;

String messageDigest(String message) {
  var state = [0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0];
  final msg = utf8.encode(message);
  final total = ((msg.length + 9 + 63) ~/ 64) * 64;
  final bytes = List<int>.filled(total, 0);
  bytes.setRange(0, msg.length, msg);
  bytes[msg.length] = 0x80;
  final bitLength = msg.length * 8;
  for (var i = 0; i < 8; i++) {
    bytes[total - 1 - i] = (bitLength >> (8 * i)) & 0xff;
  }
  for (var blk = 0; blk < total ~/ 64; blk++) {
    final w = List<int>.filled(80, 0);
    for (var j = 0; j < 64; j++) {
      w[j ~/ 4] |= bytes[blk * 64 + j] << ((3 - j % 4) * 8);
    }
    for (var j = 16; j < 80; j++) {
      w[j] = rotl(w[j - 3] ^ w[j - 8] ^ w[j - 14] ^ w[j - 16], 1);
    }
    var a = state[0], b = state[1], c = state[2], d = state[3], e = state[4];
    for (var j = 0; j < 80; j++) {
      int f, k;
      switch (j ~/ 20) {
        case 0:
          f = (b & c) | (~b & d & 0xffffffff);
          k = 0x5a827999;
        case 1:
          f = b ^ c ^ d;
          k = 0x6ed9eba1;
        case 2:
          f = (b & c) | (b & d) | (c & d);
          k = 0x8f1bbcdc;
        default:
          f = b ^ c ^ d;
          k = 0xca62c1d6;
      }
      final temp = (rotl(a, 5) + f + e + k + w[j]) & 0xffffffff;
      e = d;
      d = c;
      c = rotl(b, 30);
      b = a;
      a = temp;
    }
    state[0] = (state[0] + a) & 0xffffffff;
    state[1] = (state[1] + b) & 0xffffffff;
    state[2] = (state[2] + c) & 0xffffffff;
    state[3] = (state[3] + d) & 0xffffffff;
    state[4] = (state[4] + e) & 0xffffffff;
  }
  return state.map((s) => s.toRadixString(16).padLeft(8, '0')).join();
}

void main() {
  print(messageDigest("Ars longa, vita brevis"));
}
