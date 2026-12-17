// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

String menu(List<String> lst) {
  if (lst.isEmpty) return '';
  final n = lst.length;
  while (true) {
    stdout.write('\n   M E N U\n\n');
    for (var i = 0; i < n; i++) {
      stdout.write('${i + 1}: ${lst[i]}\n');
    }
    stdout.write('\nEnter your choice 1 - $n : ');
    final line = stdin.readLineSync();
    if (line == null) return 'Exit';
    final index = int.tryParse(line.trim());
    if (index != null && index >= 1 && index <= n) {
      return lst[index - 1];
    }
  }
}

void main() {
  final lst = ['fee fie', 'huff and puff', 'mirror mirror', 'tick tock', 'Exit'];
  while (true) {
    final choice = menu(lst);
    if (choice == 'Exit') {
      stdout.write('\nGoodbye!\n');
      break;
    }
    stdout.write('\nYou chose : $choice\n');
  }
}
