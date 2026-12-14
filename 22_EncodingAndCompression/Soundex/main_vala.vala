// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string get_code(char c) {
  switch (c) {
    case 'B': case 'F': case 'P': case 'V': return "1";
    case 'C': case 'G': case 'J': case 'K': case 'Q': case 'S': case 'X': case 'Z': return "2";
    case 'D': case 'T': return "3";
    case 'L': return "4";
    case 'M': case 'N': return "5";
    case 'R': return "6";
    case 'H': case 'W': return "-";
    default: return "";
  }
}

string soundex(string name) {
  string s = name.up();
  var result = new StringBuilder();
  result.append_c(s[0]);
  string prev = get_code(s[0]);
  int count = 1;
  for (int i = 1; i < s.length; i++) {
    if (count == 4) break;
    string curr = get_code(s[i]);
    if (curr != "" && curr != "-" && curr != prev) {
      result.append(curr);
      count++;
    }
    if (curr != "-") prev = curr;
  }
  while (result.len < 4) result.append_c('0');
  return result.str.substring(0, 4);
}

void main() {
  string[] names = { "Ashcraft", "Ashcroft", "Gauss", "Ghosh", "Hilbert", "Heilbronn", "Lee", "Lloyd",
                     "Moses", "Pfister", "Robert", "Rupert", "Rubin", "Tymczak", "Soundex", "Example" };
  string[] codes = { "A261", "A261", "G200", "G200", "H416", "H416", "L000", "L300",
                     "M220", "P236", "R163", "R163", "R150", "T522", "S532", "E251" };
  for (int i = 0; i < names.length; i++) {
    print("%-9s -> %s -> %s\n", names[i], codes[i], (soundex(names[i]) == codes[i]).to_string());
  }
}
