// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final s = [1, 2, 2, 3, 4, 4, 5];

  // There is no output as 'prev' is created anew each time
  // around the loop and set to zero.
  for (var i = 0; i < s.length; i++) {
    final curr = s[i];
    var prev = 0;
    if (i > 0 && curr == prev) {
      print(i);
    }
    prev = curr;
  }

  // Now 'prev' is created only once and reassigned
  // each time around the loop producing the desired output.
  var prev = 0;
  for (var i = 0; i < s.length; i++) {
    final curr = s[i];
    if (i > 0 && curr == prev) {
      print(i);
    }
    prev = curr;
  }
}
