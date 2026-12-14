// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's BigInt does the big-number work.
String show(String label, Object value) => '${label.padRight(24)} $value';

void main() {
  final n = BigInt.parse('9516311845790656153499716760847001433441357'); // p*q = modulus
  final e = BigInt.from(65537);
  final d = BigInt.parse('5617843187844953170308463622230283376298685');

  const message = 'Rosetta Code!';
  print(show('message', message));

  final bytes = message.codeUnits;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  print(show('hex data', "b'$hex'"));

  final plain = BigInt.parse(hex, radix: 16);
  print(show('plain text integer', plain));
  if (plain > n) throw Exception('plain text too large for key');

  final encrypted = plain.modPow(e, n);
  print(show('encrypted text integer', encrypted));

  final decrypted = encrypted.modPow(d, n);
  print(show('decrypted text integer', decrypted));

  var dhex = decrypted.toRadixString(16);
  if (dhex.length.isOdd) dhex = '0$dhex';
  final out = <int>[
    for (var i = 0; i < dhex.length; i += 2) int.parse(dhex.substring(i, i + 2), radix: 16)
  ];
  print(show('message', String.fromCharCodes(out)));
}
