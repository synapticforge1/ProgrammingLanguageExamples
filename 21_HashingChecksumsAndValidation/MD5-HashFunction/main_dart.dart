// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:math' as math;

const int mask = 0xFFFFFFFF;

int rol(int v, int amt) => ((v << amt) | (v >> (32 - amt))) & mask;

int mixFunction(int round, List<int> abcd) {
  switch (round) {
    case 0:
      return (abcd[1] & abcd[2]) | (~abcd[1] & mask & abcd[3]);
    case 1:
      return (abcd[3] & abcd[1]) | (~abcd[3] & mask & abcd[2]);
    case 2:
      return abcd[1] ^ abcd[2] ^ abcd[3];
    default:
      return abcd[2] ^ (abcd[1] | (~abcd[3] & mask));
  }
}

List<int> md5(List<int> msg) {
  const m = [1, 5, 3, 7];
  const o = [0, 1, 5, 0];
  const rots = [
    [7, 12, 17, 22],
    [5, 9, 14, 20],
    [4, 11, 16, 23],
    [6, 10, 15, 21],
  ];
  final k = List<int>.generate(64, (i) => (math.sin(i + 1).abs() * 4294967296.0).floor());
  var h = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476];

  final mlen = msg.length;
  final grps = 1 + (mlen + 8) ~/ 64;
  final msg2 = List<int>.filled(64 * grps, 0);
  for (var i = 0; i < mlen; i++) {
    msg2[i] = msg[i];
  }
  msg2[mlen] = 0x80;
  final bits = 8 * mlen;
  for (var i = 0; i < 8; i++) {
    msg2[64 * grps - 8 + i] = (bits >> (8 * i)) & 0xFF;
  }

  for (var grp = 0; grp < grps; grp++) {
    final w = List<int>.generate(16, (i) {
      final b = grp * 64 + 4 * i;
      return msg2[b] | (msg2[b + 1] << 8) | (msg2[b + 2] << 16) | (msg2[b + 3] << 24);
    });
    final abcd = List<int>.from(h);
    for (var p = 0; p < 4; p++) {
      for (var q = 0; q < 16; q++) {
        final g = (m[p] * q + o[p]) % 16;
        final f = (abcd[1] +
                rol((abcd[0] + mixFunction(p, abcd) + k[q + 16 * p] + w[g]) & mask, rots[p][q % 4])) &
            mask;
        abcd[0] = abcd[3];
        abcd[3] = abcd[2];
        abcd[2] = abcd[1];
        abcd[1] = f;
      }
    }
    for (var p = 0; p < 4; p++) {
      h[p] = (h[p] + abcd[p]) & mask;
    }
  }

  final out = <int>[];
  for (final word in h) {
    for (var i = 0; i < 4; i++) {
      out.add((word >> (8 * i)) & 0xFF);
    }
  }
  return out;
}

void main() {
  const input = 'Hello, World!';
  final digest = md5(utf8.encode(input));
  final hex = digest.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  print('Original Text: $input');
  print('MD5 Hash:      $hex');
}
