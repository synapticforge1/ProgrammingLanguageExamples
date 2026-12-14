// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String encrypt(String message, String key) {
  // Converted to uppercase, non-alpha characters stripped out.
  final text = message.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
  final sb = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final c = text.codeUnitAt(i);
    final k = key.codeUnitAt(i % key.length);
    sb.writeCharCode(((k + c - 2 * 65) % 26) + 65);
  }
  return sb.toString();
}

String decrypt(String message, String key) {
  final sb = StringBuffer();
  for (var i = 0; i < message.length; i++) {
    final c = message.codeUnitAt(i);
    final k = key.codeUnitAt(i % key.length);
    sb.writeCharCode(((c - k - 2 * 65) % 26) + 65);
  }
  return sb.toString();
}

void main() {
  const text = 'Beware the Jabberwock, my son! The jaws that bite, the claws that catch!';
  const key = 'VIGENERECIPHER';

  final encr = encrypt(text, key);
  final decr = decrypt(encr, key);

  print(text);
  print('Encrypted: $encr');
  print('Decrypted: $decr');
}
