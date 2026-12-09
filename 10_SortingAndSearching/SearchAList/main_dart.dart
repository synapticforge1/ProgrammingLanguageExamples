// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final haystack = ["Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"];
  for (final needle in ["Washington", "Bush"]) {
    final idx = haystack.indexOf(needle);
    if (idx < 0) {
      print("$needle is not in haystack");
    } else {
      print("$idx $needle");
    }
  }
}
