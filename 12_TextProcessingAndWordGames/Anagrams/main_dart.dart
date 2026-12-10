// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  var words = File('rsc/unixdict.txt').readAsLinesSync().where((w) => w.isNotEmpty);
  // a Dart map keeps insertion order, so the output is deterministic
  var anagram = <String, List<String>>{};
  for (var word in words) {
    var key = (word.split('')..sort()).join();
    anagram.putIfAbsent(key, () => []).add(word);
  }
  var count = anagram.values.map((ana) => ana.length).reduce((a, b) => a > b ? a : b);
  for (var ana in anagram.values) {
    if (ana.length >= count) {
      print('[' + ana.map((w) => "'$w'").join(', ') + ']');
    }
  }
}
