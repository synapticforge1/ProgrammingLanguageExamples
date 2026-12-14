// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

const printable = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#\$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
String minstdShuffle(String s) {
  final chars = s.split('');
  var state = 1;
  for (var i = chars.length - 1; i > 0; i--) {
    state = state * 48271 % 2147483647;
    final j = state % (i + 1);
    final t = chars[i];
    chars[i] = chars[j];
    chars[j] = t;
  }
  return chars.join();
}

String encode(String plaintext, String key) =>
    plaintext.split('').map((c) => key[printable.indexOf(c)]).join();

String decode(String ciphertext, String key) =>
    ciphertext.split('').map((c) => printable[key.indexOf(c)]).join();

void main() {
  final exampleKey = minstdShuffle(printable);
  const original = "A simple example.";
  final encoded = encode(original, exampleKey);
  final decoded = decode(encoded, exampleKey);
  stdout.write("The original is: $original\n");
  stdout.write("Encoding it with the key: $exampleKey\n");
  stdout.write("Gives: $encoded\n");
  stdout.write("Decoding it by the same key gives: $decoded\n");
}
