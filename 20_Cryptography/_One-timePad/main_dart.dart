// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

const pad = 'rsc/pad.1tp'; // the task's Wikipedia example pad (never changed)
const copy = 'otp_demo.1tp'; // temporary working copy, deleted at the end
const message = 'SEND MORE MONEY TO THE OLD MILL AT NOON';

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
String letters(String s) => s.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
String shift(String text, String key, int sign) {
  final sb = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final v = (text.codeUnitAt(i) - 65 + sign * (key.codeUnitAt(i) - 65) + 26) % 26;
    sb.writeCharCode(v + 65);
  }
  return sb.toString();
}

List<String> readLines(String path) {
  final lines = File(path).readAsStringSync().split('\n');
  lines.removeLast(); // text after the final newline
  return lines;
}

void writeLines(String path, List<String> lines) {
  File(path).writeAsStringSync(lines.join('\n') + '\n');
}

// Use the next unused pad line: return its index and mark it used with '-'.
int useKey(List<String> lines) {
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].startsWith(' ')) {
      lines[i] = '-' + lines[i].substring(1);
      return i;
    }
  }
  throw StateError('pad is all used up');
}

void main() {
  File(pad).copySync(copy);
  var lines = readLines(copy);
  final used = lines.where((l) => l.startsWith('-')).length;
  print('Pad copy $copy: ${lines.length} lines, $used used');

  final plain = letters(message);
  print('Message    : $message');
  print('Plaintext  : $plain');

  final idx = useKey(lines);
  var key = letters(lines[idx]).substring(0, plain.length);
  print('Pad line   : ${idx + 1}');
  print('Key letters: $key');
  final cipher = shift(plain, key, 1);
  print('Ciphertext : $cipher');
  writeLines(copy, lines);

  print('Pad copy after encryption:');
  for (final line in readLines(copy)) {
    print(line.trimRight());
  }

  // The receiver's side: the same pad line, now marked used, decrypts the message.
  lines = readLines(copy);
  key = letters(lines[idx]).substring(0, cipher.length);
  print('Decrypted  : ${shift(cipher, key, -1)}');

  File(copy).deleteSync();
  print('Pad copy deleted.');
}
