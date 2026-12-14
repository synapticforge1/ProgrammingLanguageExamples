// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
List<int> toSeq(int x) {
  int i;
  for (i = 9; i > 0; i--) {
    if ((x & (127 << i * 7)) != 0) break;
  }
  final out = <int>[];
  for (var j = 0; j <= i; j++) {
    out.add(((x >> ((i - j) * 7)) & 127) | 128);
  }
  out[i] ^= 128;
  return out;
}

int fromSeq(List<int> seq) {
  var r = 0;
  for (final b in seq) {
    r = (r << 7) | (b & 127);
    if (b & 128 == 0) break;
  }
  return r;
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
String octetBits(int b) => (b & 255).toRadixString(2).padLeft(8, '0');

String binString(int x) {
  var n = 1;
  while (n < 8 && (x >> (8 * n)) != 0) {
    n++;
  }
  return [for (var i = n - 1; i >= 0; i--) octetBits((x >> (8 * i)) & 255)].join('_');
}

// Most significant group first, continuation flag set on all but the first octet.
String vlqString(List<int> seq) =>
    [for (var i = 0; i < seq.length; i++) octetBits((seq[i] & 127) | (i > 0 ? 128 : 0))].join('_');

void main() {
  final xs = [254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff];
  for (final x in xs) {
    final s = toSeq(x);
    print('int: ${x.toString().padLeft(7)} bin: ${binString(x).padLeft(26)} '
        'vlq: ${vlqString(s).padLeft(35)} vlq->int: ${fromSeq(s).toString().padLeft(7)}');
  }
}
