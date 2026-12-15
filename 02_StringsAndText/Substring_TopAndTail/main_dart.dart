// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
  for (String word in ["knights", "socks", "brooms"]) {
    print("['${word.substring(1)}', '${word.substring(0, word.length - 1)}', '${word.substring(1, word.length - 1)}']");
  }
}
