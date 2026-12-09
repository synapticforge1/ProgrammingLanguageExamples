import 'dart:io';
import 'dart:collection';

void main() async {
  var lines = await File('unixdict.txt').readAsLines();
  var isograms = <int, List<String>>{};
  for (var word in lines) {
    var charCounts = SplayTreeMap<String, int>();
    word.toLowerCase().split('').forEach((char) {
      charCounts.update(char, (value) => value + 1, ifAbsent: () => 1);
    });
    var values = charCounts.values;
    if (values.toSet().length == 1) {
      isograms.update(values.first, (list) => list..add(word),
          ifAbsent: () => [word]);
    }
  }
  isograms.remove(null);
  isograms.updateAll((key, value) => value
    ..sort((a, b) => b.length.compareTo(a.length) == 0
        ? a.compareTo(b)
        : b.length.compareTo(a.length)));
  var keys = isograms.keys.toList()..sort((a, b) => b.compareTo(a));
  for (var k in keys) {
    if (k > 1) {
      print('(${isograms[k]!.length}) $k-isograms: ${isograms[k]}');
    }
  }
  var minChars = 10;
  var largeHeterograms =
      isograms[1]!.where((word) => word.length > minChars).toList();
  print('');
  print(
      '(${largeHeterograms.length}) heterograms with more than $minChars chars:');
  print(largeHeterograms.join('\n'));
}
