// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cpp.cpp (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

// Returns true if strings s1 and s2 differ by one character.
bool oneAway(String s1, String s2) {
  if (s1.length != s2.length) return false;
  var diff = 0;
  for (var i = 0; i < s1.length; i++) {
    if (s1.codeUnitAt(i) != s2.codeUnitAt(i)) {
      if (++diff > 1) return false;
    }
  }
  return diff == 1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
void wordLadder(List<String> words, String from, String to) {
  var poss = words.where((w) => w.length == from.length).toList();
  final queue = <List<String>>[
    [from]
  ];
  for (var head = 0; head < queue.length; head++) {
    final curr = queue[head];
    final last = curr.last;
    final next = poss.where((w) => oneAway(w, last)).toList();
    if (next.contains(to)) {
      print([...curr, to].join(' -> '));
      return;
    }
    poss = poss.where((w) => !oneAway(w, last)).toList();
    for (final w in next) {
      queue.add([...curr, w]);
    }
  }
  print('$from can not be turned into $to');
}

void main() {
  final words = File('rsc/unixdict.txt')
      .readAsLinesSync()
      .map((w) => w.trim().toLowerCase())
      .where((w) => w.isNotEmpty)
      .toList();
  for (final p in [
    ['boy', 'man'],
    ['girl', 'lady'],
    ['john', 'jane'],
    ['alien', 'drool'],
    ['child', 'adult'],
  ]) {
    wordLadder(words, p[0], p[1]);
  }
}
