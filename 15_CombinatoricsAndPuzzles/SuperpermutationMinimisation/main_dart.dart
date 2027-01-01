// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
import 'dart:io';
import 'dart:math' as math;

const int maxN = 7;

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
List<String> permutations(String s) {
  final out = <String>[];
  final used = List<bool>.filled(s.length, false);
  void rec(String prefix) {
    if (prefix.length == s.length) {
      out.add(prefix);
      return;
    }
    for (var i = 0; i < s.length; i++) {
      if (used[i]) continue;
      used[i] = true;
      rec(prefix + s[i]);
      used[i] = false;
    }
  }

  rec('');
  return out;
}

String allChars(int n) => 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.substring(0, n);

void check(String sp, List<String> allperms) {
  for (final p in allperms) {
    if (!sp.contains(p)) throw StateError('Not every permutation is in the superpermutation');
  }
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
String sPerm0(int n) {
  final allperms = permutations(allChars(n));
  var sp = allperms[0];
  final tofind = allperms.sublist(1).toSet();
  while (tofind.isNotEmpty) {
    var done = false;
    for (var skip = 1; skip < n && !done; skip++) {
      final tail = sp.substring(sp.length - n).substring(0, skip);
      for (final trialAdd in permutations(tail)) {
        final trialPerm = (sp + trialAdd).substring(sp.length + trialAdd.length - n);
        if (tofind.contains(trialPerm)) {
          sp += trialAdd;
          tofind.remove(trialPerm);
          done = true;
          break;
        }
      }
    }
    if (!done) throw StateError('no progress');
  }
  check(sp, allperms);
  return sp;
}

// Concatenate all perms, last to first, if not already part of the concatenation.
String sPerm1(int n) {
  final allperms = permutations(allChars(n))..sort();
  var sp = '';
  for (var i = allperms.length - 1; i >= 0; i--) {
    if (!sp.contains(allperms[i])) sp += allperms[i];
  }
  check(sp, allperms);
  return sp;
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
String sPerm2(int n) {
  final allperms = permutations(allChars(n))..sort();
  var sp = '';
  var lo = 0, hi = allperms.length; // perms[lo, hi) remain
  while (lo < hi) {
    final a = allperms[lo++];
    if (!sp.contains(a)) sp += a;
    if (lo < hi) {
      final b = allperms[--hi];
      if (!sp.contains(b)) sp += b;
    }
  }
  check(sp, allperms);
  return sp;
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
String sPerm3(int n, int sign) {
  final allperms = permutations(allChars(n))..sort();
  final perms = List<String>.of(allperms);
  var sp = '';
  while (perms.isNotEmpty) {
    final lastn = sp.length < n ? sp : sp.substring(sp.length - n);
    var best = 0, bestVal = -1000000;
    for (var i = 0; i < perms.length; i++) {
      final p = perms[i];
      var score = 0;
      for (var j = 0; j < p.length && j < lastn.length; j++) {
        if (p.codeUnitAt(j) == lastn.codeUnitAt(j)) score++;
      }
      if (sign * score > bestVal) {
        bestVal = sign * score;
        best = i;
      }
    }
    final nxt = perms.removeAt(best);
    if (!sp.contains(nxt)) sp += nxt;
  }
  check(sp, allperms);
  return sp;
}

String sPerm3Max(int n) => sPerm3(n, 1);
String sPerm3Min(int n) => sPerm3(n, -1);

String pad(String s, int w) => s.padLeft(w);

void main() {
  final algos = <(String, String, String Function(int))>[
    ('s_perm0', 'Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars', sPerm0),
    ('s_perm1', 'Uses algorithm of concatenating all perms in order if not already part\nof concatenation.', sPerm1),
    ('s_perm2', 'Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.', sPerm2),
    ('s_perm3_max', 'Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...', sPerm3Max),
    ('s_perm3_min', 'Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...', sPerm3Min),
  ];
  final longest = <int>[];
  var f = 1;
  for (var n = 0; n <= maxN; n++) {
    if (n > 0) f *= n;
    longest.add(f * n);
  }

  print('Generate a short Superpermutation of n characters A... as a string using various algorithms.');
  final weights = <(String, double)>[];
  final runtimes = <(String, double)>[];
  for (final (name, doc, func) in algos) {
    print('\n###\n### $name\n###');
    print('\n$doc\n');
    var weight = 1.0;
    final watch = Stopwatch();
    for (var n = 1; n <= maxN; n++) {
      watch.start();
      final len = func(n).length;
      watch.stop();
      final r = len / longest[n];
      final wt = r * r;
      print('  For N=$n: SP length ${pad('$len', 5)} Max: ${pad('${longest[n]}', 5)} Weight: ${pad(wt.toStringAsFixed(2), 5)}');
      weight *= wt;
    }
    weight = 1 / math.pow(weight, 1 / maxN);
    print('${' ' * 29} Overall Weight: ${pad(weight.toStringAsFixed(2), 5)}');
    weights.add((name, weight));
    final seconds = watch.elapsedMicroseconds / 1e6;
    stderr.writeln('  $name: ${seconds.toStringAsFixed(1)} seconds');
    runtimes.add((name, seconds));
  }

  print('\n###\n### Algorithms ordered by shortest superpermutations first\n###');
  weights.sort((a, b) => b.$2.compareTo(a.$2));
  for (final (name, w) in weights) {
    print('${pad(name, 12)} (${w.toStringAsFixed(3)})');
  }

  stderr.writeln('\n###\n### Algorithms ordered by shortest runtime first\n###');
  runtimes.sort((a, b) => a.$2.compareTo(b.$2));
  for (final (name, t) in runtimes) {
    stderr.writeln('${pad(name, 12)} (${t.toStringAsFixed(3)})');
  }
  stdout.flush();
}
