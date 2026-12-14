// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
String encryptTransposition(int key, String message) {
  final clean = message.replaceAll(' ', '');
  final rows = (clean.length + key - 1) ~/ key;
  final padded = clean.padRight(rows * key, 'X');
  final sb = StringBuffer();
  for (var col = 0; col < key; col++) {
    for (var row = 0; row < rows; row++) {
      sb.write(padded[col + row * key]);
    }
  }
  return sb.toString();
}

String decryptTransposition(int key, String ciphertext) {
  final rows = (ciphertext.length + key - 1) ~/ key;
  final grid = List<String>.filled(ciphertext.length, '');
  var idx = 0;
  for (var col = 0; col < key; col++) {
    for (var row = 0; row < rows; row++) {
      final index = col + row * key;
      if (idx < ciphertext.length) {
        grid[index] = ciphertext[idx];
        idx++;
      }
    }
  }
  return grid.join();
}

void main() {
  const key = 4;
  const original = 'MEETMEATTHEPARK';
  final encrypted = encryptTransposition(key, original);
  final decrypted = decryptTransposition(key, encrypted);
  print('Key:       $key');
  print('Original:  $original');
  print('Encrypted: $encrypted');
  print('Decrypted: $decrypted');
}
