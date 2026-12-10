// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scriptedInput instead of the keyboard, and the start word is fixed.
const startWord = 'boat';
const scriptedInput = ['alice bob', 'coat', 'cat', 'cart', 'dart', 'dirt', 'dirty', 'dusty'];
int scriptPos = 0;

// Stand-in for stdin.readLineSync(): print the prompt and the next scripted line.
String readScripted(String prompt) {
  final line = scriptedInput[scriptPos++];
  print(prompt + line);
  return line;
}

final wordRegexp = RegExp(r'^[a-z]{3,}$');

Set<String> loadDictionary(String fname) {
  final f = File(fname);
  if (!f.existsSync()) {
    print('File not found: $fname');
    return <String>{};
  }
  return f
      .readAsLinesSync()
      .map((w) => w.trim().toLowerCase())
      .where((w) => wordRegexp.hasMatch(w))
      .toSet();
}

String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

List<String> getPlayers() {
  final names = readScripted('Space separated list of contestants (leave empty for single player): ').trim();
  if (names.isEmpty) return ['User'];
  return names.split(RegExp(r'\s+')).map(capitalize).toList();
}

bool isWordiff(List<String> wordiffs, String word, Set<String> dic, [bool comment = true]) {
  if (!dic.contains(word)) {
    if (comment) print('That word is not in my dictionary');
    return false;
  }
  if (wordiffs.contains(word)) {
    if (comment) print('That word was already used.');
    return false;
  }
  final prev = wordiffs.last;
  if (word.length < prev.length) return isWordiffRemoval(word, prev, comment);
  if (word.length > prev.length) return isWordiffInsertion(word, prev, comment);
  return isWordiffChange(word, prev, comment);
}

bool isWordiffRemoval(String word, String prev, bool comment) {
  var ans = false;
  for (var i = 0; i < prev.length; i++) {
    if (prev.substring(0, i) + prev.substring(i + 1) == word) {
      ans = true;
      break;
    }
  }
  if (!ans && comment) print('Word is not derived by removal of one letter.');
  return ans;
}

bool isWordiffInsertion(String word, String prev, bool comment) {
  final diff = List<int>.filled(26, 0);
  for (final c in word.codeUnits) {
    diff[c - 97]++;
  }
  for (final c in prev.codeUnits) {
    diff[c - 97]--;
  }
  var extra = 0;
  for (final d in diff) {
    if (d > 0) extra += d;
  }
  if (extra != 1) {
    if (comment) print('More than one character insertion difference.');
    return false;
  }
  var ans = false;
  for (var i = 0; i < word.length; i++) {
    if (word.substring(0, i) + word.substring(i + 1) == prev) {
      ans = true;
      break;
    }
  }
  if (!ans && comment) print('Word is not derived by insertion of one letter.');
  return ans;
}

bool isWordiffChange(String word, String prev, bool comment) {
  var diffcount = 0;
  for (var i = 0; i < word.length; i++) {
    if (word[i] != prev[i]) diffcount++;
  }
  if (diffcount != 1) {
    if (comment) print('More or less than exactly one character changed.');
    return false;
  }
  return true;
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
List<String> couldHaveGot(List<String> wordiffs, Set<String> dic, [int limit = 10]) {
  final found = dic.where((w) => !wordiffs.contains(w) && isWordiff(wordiffs, w, dic, false)).toList();
  found.sort();
  return found.take(limit).toList();
}

void main() {
  print('--- WELCOME TO WORDIFF ---');
  print('HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.');
  print('Example: CAT -> COAT -> BOAT -> BOT');
  print('-' * 26);

  print('Initializing dictionary...');
  final dic = loadDictionary('rsc/words.txt');
  if (dic.isEmpty) {
    print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
    return;
  }

  // The start word must be three or four letters long
  if (!dic.contains(startWord) || (startWord.length != 3 && startWord.length != 4)) {
    throw StateError('bad start word');
  }
  final wordiffs = <String>[startWord];

  final players = getPlayers();
  print('\nStarting word: $startWord');

  for (var turn = 0;; turn++) {
    final name = players[turn % players.length];
    final word = readScripted('$name (${wordiffs.last}): ').trim().toLowerCase();
    if (isWordiff(wordiffs, word, dic)) {
      wordiffs.add(word);
    } else {
      print('\nGAME OVER $name!');
      final suggestions = couldHaveGot(wordiffs, dic);
      if (suggestions.isNotEmpty) {
        print('You could have used: ${suggestions.join(', ')}');
      }
      break;
    }
  }
}
