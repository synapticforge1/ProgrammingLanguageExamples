// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
List<int> wordle(List<int> answer, List<int> guess) {
  final answerCopy = List<int>.from(answer);
  final result = List<int>.filled(guess.length, 0);
  for (var i = 0; i < guess.length; i++) {
    if (guess[i] == answerCopy[i]) {
      answerCopy[i] = 0;
      result[i] = 2;
    }
  }
  for (var i = 0; i < guess.length; i++) {
    if (result[i] == 2) continue;
    final index = answerCopy.indexOf(guess[i]);
    if (index >= 0) {
      answerCopy[index] = 0;
      result[i] = 1;
    }
  }
  return result;
}

String wordleReport(String target, String guess) {
  const names = ['gray', 'amber', 'green'];
  final a = target.runes.toList(), g = guess.runes.toList();
  if (a.length != 5) return '$target: Expected 5 character target.';
  if (g.length != 5) return '$guess: Expected 5 character guess.';
  final scores = wordle(a, g);
  return '$target -> $guess -> $scores -> ${scores.map((s) => names[s]).join(' ')}';
}

void main() {
  const pairs = [
    ['ALLOW', 'LOLLY'], ['CHANT', 'LATTE'], ['ROBIN', 'ALERT'],
    ['ROBIN', 'SONIC'], ['ROBIN', 'ROBIN'], ['BULLY', 'LOLLY'],
    ['ADAPT', 'SÅLÅD'], ['Ukraine', 'Ukraíne'], ['BBAAB', 'BBBBBAA'],
    ['BBAABBB', 'AABBBAA'],
  ];
  final out = StringBuffer('Target -> Guess -> Scores\n\n');
  for (final p in pairs) {
    out.writeln(wordleReport(p[0], p[1]));
  }
  stdout.add(utf8.encode(out.toString()));
}
