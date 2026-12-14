// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String doChao(String msg, String lalpha, String ralpha, int en, int show) {
  msg = correctCase(msg);
  String out = "";
  String lVar = lalpha;
  String rVar = ralpha;
  if (show == 1) {
    print("=" * 54);
    print("          left:${" " * 21}right: ");
    print("=" * 54);
    print("$lVar $rVar\n");
  }
  for (final ch in msg.split('')) {
    if (en == 1) {
      final w = rotateWheels(lVar, rVar, ch);
      lVar = w[0];
      rVar = w[1];
      out += lVar[0];
    } else {
      final w = rotateWheels(rVar, lVar, ch);
      rVar = w[0];
      lVar = w[1];
      out += rVar[0];
    }
    final s = scrambleWheels(lVar, rVar);
    lVar = s[0];
    rVar = s[1];
    if (show == 1) {
      print("$lVar $rVar");
    }
  }
  return out;
}

String correctCase(String s) =>
    s.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');

List<String> rotateWheels(String lalph, String ralph, String key) {
  final newin = ralph.indexOf(key);
  return [permu(lalph, newin), permu(ralph, newin)];
}

String permu(String alp, int num) => alp.substring(num) + alp.substring(0, num);

List<String> scrambleWheels(String lalph, String ralph) {
  final l = lalph[0] + lalph.substring(2, 14) + lalph[1] + lalph.substring(14);
  final r = ralph.substring(1, 3) +
      ralph.substring(4, 15) +
      ralph[3] +
      ralph.substring(15) +
      ralph[0];
  return [l, r];
}

void main() {
  const lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
  const ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
  const msg = "WELLDONEISBETTERTHANWELLSAID";
  print("L: $lalpha");
  print("R: $ralpha");
  print("I: $msg");
  final cipher = doChao(msg, lalpha, ralpha, 1, 0);
  print("O: $cipher\n");
  doChao(msg, lalpha, ralpha, 1, 1);
  print("");
  print("D: ${doChao(cipher, lalpha, ralpha, 0, 0)}");
}
