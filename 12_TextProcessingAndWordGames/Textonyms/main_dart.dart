// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

const localPath = 'rsc/unixdict.txt';

final ch2num = <String, String>{
  for (final (i, chars) in 'abc def ghi jkl mno pqrs tuv wxyz'.split(' ').indexed)
    for (final ch in chars.split('')) ch: '${i + 2}',
};

void main() {
  final f = File(localPath);
  if (!f.existsSync()) {
    print("Error: The file '$localPath' was not found.");
    return;
  }
  final words = f.readAsStringSync().toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  final wordSet = words.toSet();
  final num2words = <String, List<String>>{};
  var reject = 0;
  for (final word in words) {
    final sb = StringBuffer();
    var valid = true;
    for (final ch in word.split('')) {
      final d = ch2num[ch];
      if (d == null) {
        valid = false;
        break;
      }
      sb.write(d);
    }
    if (!valid) {
      reject++;
      continue;
    }
    num2words.putIfAbsent(sb.toString(), () => []).add(word);
  }
  final moreThanOne = num2words.values.where((v) => v.length > 1).length;
  final maxPerNum = num2words.values.map((v) => v.length).reduce((a, b) => a > b ? a : b);

  print("Read ${words.length} words from '$localPath'");
  print('\nThere are ${words.length - reject} words in $localPath which can be represented by the Textonyms mapping.');
  print('They require ${num2words.length} digit combinations to represent them.');
  print('$moreThanOne digit combinations represent Textonyms.');
  print('\nThe numbers mapping to the most words map to $maxPerNum words each:');
  final most = num2words.keys.where((k) => num2words[k]!.length == maxPerNum).toList()..sort();
  for (final k in most) {
    print('  $k maps to: ${num2words[k]!.join(', ')}');
  }

  // Interactive conversions: fixed moves instead of stdin, so the output is deterministic
  for (final move in ['269', 'paw', 'home', '12', '9999999999', '']) {
    print('\nType a number or a word to get the translation and textonyms: $move');
    final inp = move.trim().toLowerCase();
    if (inp.isEmpty) {
      print('Thank you');
      break;
    }
    if (inp.split('').every((c) => '23456789'.contains(c))) {
      final w = num2words[inp];
      if (w != null) {
        print('  Number $inp has the following textonyms in the dictionary: ${w.join(', ')}');
      } else {
        print('  Number $inp has no textonyms in the dictionary.');
      }
    } else if (inp.split('').every(ch2num.containsKey)) {
      final num = inp.split('').map((c) => ch2num[c]!).join();
      final w = num2words[num] ?? <String>[];
      print("  Word $inp is${wordSet.contains(inp) ? '' : "n't"} in the dictionary and is number $num with textonyms: ${w.join(', ')}");
    } else {
      print("  I don't understand '$inp'");
    }
  }
}
