// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's standard library has no SHA-256, so it is hand-written (one block per 5-letter message); one isolate per first letter.
import 'dart:isolate';
import 'dart:typed_data';

const hashes = [
  '1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad',
  '3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b',
  '74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f',
];

const k = <int>[
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

const mask = 0xFFFFFFFF;

int ror(int x, int n) => ((x >> n) | (x << (32 - n))) & mask;

// SHA-256 of a 5-byte message (the padded message is a single block); fills out with the 8 digest words.
void sha256of5(int b0, int b1, int b2, int b3, int b4, Uint32List w, List<int> out) {
  w[0] = (b0 << 24) | (b1 << 16) | (b2 << 8) | b3;
  w[1] = (b4 << 24) | 0x800000;
  for (var i = 2; i < 15; i++) {
    w[i] = 0;
  }
  w[15] = 40; // message length in bits
  for (var i = 16; i < 64; i++) {
    final s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3);
    final s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10);
    w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & mask;
  }
  var a = 0x6a09e667, b = 0xbb67ae85, c = 0x3c6ef372, d = 0xa54ff53a;
  var e = 0x510e527f, f = 0x9b05688c, g = 0x1f83d9ab, h = 0x5be0cd19;
  for (var i = 0; i < 64; i++) {
    final t1 = (h + (ror(e, 6) ^ ror(e, 11) ^ ror(e, 25)) + ((e & f) ^ (~e & mask & g)) + k[i] + w[i]) & mask;
    final t2 = ((ror(a, 2) ^ ror(a, 13) ^ ror(a, 22)) + ((a & b) ^ (a & c) ^ (b & c))) & mask;
    h = g; g = f; f = e; e = (d + t1) & mask; d = c; c = b; b = a; a = (t1 + t2) & mask;
  }
  out[0] = (a + 0x6a09e667) & mask; out[1] = (b + 0xbb67ae85) & mask;
  out[2] = (c + 0x3c6ef372) & mask; out[3] = (d + 0xa54ff53a) & mask;
  out[4] = (e + 0x510e527f) & mask; out[5] = (f + 0x9b05688c) & mask;
  out[6] = (g + 0x1f83d9ab) & mask; out[7] = (h + 0x5be0cd19) & mask;
}

// Tries every password starting with `first`; returns, per hash, the password found (or '').
List<String> brute(int first) {
  final targets = [
    for (final h in hashes) [for (var i = 0; i < 8; i++) int.parse(h.substring(i * 8, i * 8 + 8), radix: 16)],
  ];
  final found = List<String>.filled(hashes.length, '');
  final w = Uint32List(64);
  final digest = List<int>.filled(8, 0);
  for (var b1 = 97; b1 < 123; b1++) {
    for (var b2 = 97; b2 < 123; b2++) {
      for (var b3 = 97; b3 < 123; b3++) {
        for (var b4 = 97; b4 < 123; b4++) {
          sha256of5(first, b1, b2, b3, b4, w, digest);
          for (var t = 0; t < targets.length; t++) {
            final tg = targets[t];
            if (digest[0] == tg[0] && digest[1] == tg[1] && digest[2] == tg[2] && digest[3] == tg[3] &&
                digest[4] == tg[4] && digest[5] == tg[5] && digest[6] == tg[6] && digest[7] == tg[7]) {
              found[t] = String.fromCharCodes([first, b1, b2, b3, b4]);
            }
          }
        }
      }
    }
  }
  return found;
}

Future<void> main() async {
  final results = await Future.wait([
    for (var c = 97; c < 123; c++) Isolate.run(() => brute(c)),
  ]);
  // Print in the task's hash order, not in the order the isolates finish.
  for (var i = 0; i < hashes.length; i++) {
    for (final r in results) {
      if (r[i] != '') print('${r[i]} => ${hashes[i]}');
    }
  }
}
