// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  var s = 'abcdefgh';
  var n = 2, m = 3;
  var char = 'd', chars = 'cd';
  // starting from n=2 characters in and m=3 in length;
  print(s.substring(n - 1, n + m - 1));  // 'bcd'
  // starting from n characters in, up to the end of the string;
  print(s.substring(n - 1));             // 'bcdefgh'
  // whole string minus last character;
  print(s.substring(0, s.length - 1));   // 'abcdefg'
  // starting from a known character char="d" within the string and of m length;
  var indx = s.indexOf(char);
  print(s.substring(indx, indx + m));    // 'def'
  // starting from a known substring chars="cd" within the string and of m length.
  indx = s.indexOf(chars);
  print(s.substring(indx, indx + m));    // 'cde'
}
