// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
import 'dart:convert';
import 'dart:io';

bool query(List<int> data, List<int> length) {
  final message = utf8.encode('Here am I');
  if (length[0] < message.length) return false;
  data.setRange(0, message.length, message);
  length[0] = message.length;
  return true;
}

void main() {
  final line = stdin.readLineSync();
  final size = int.tryParse((line ?? '').trim());
  if (size == null) return;
  final data = List<int>.filled(size < 16 ? 16 : size, 0);
  final length = [size];
  if (query(data, length)) {
    print(utf8.decode(data.sublist(0, length[0])));
  }
}
