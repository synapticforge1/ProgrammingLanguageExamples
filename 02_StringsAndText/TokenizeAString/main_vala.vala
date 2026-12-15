// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
  string s = "Hello,How,Are,You,Today";
  print(@"$(string.joinv(".", s.split(",")))\n");
}
