// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
string minstd_shuffle(string s) {
  var chars = new char[s.length];
  for (int i = 0; i < s.length; i++)
    chars[i] = (char) s[i];
  uint64 state = 1;
  for (int i = s.length - 1; i > 0; i--) {
    state = state * 48271 % 2147483647;
    int j = (int) (state % (i + 1));
    char t = chars[i];
    chars[i] = chars[j];
    chars[j] = t;
  }
  var sb = new StringBuilder();
  for (int i = 0; i < chars.length; i++)
    sb.append_c(chars[i]);
  return sb.str;
}

string encode(string plaintext, string key) {
  var sb = new StringBuilder();
  for (int i = 0; i < plaintext.length; i++)
    sb.append_c(key[PRINTABLE.index_of_char(plaintext[i])]);
  return sb.str;
}

string decode(string ciphertext, string key) {
  var sb = new StringBuilder();
  for (int i = 0; i < ciphertext.length; i++)
    sb.append_c(PRINTABLE[key.index_of_char(ciphertext[i])]);
  return sb.str;
}

void main() {
  string example_key = minstd_shuffle(PRINTABLE);
  string original = "A simple example.";
  string encoded = encode(original, example_key);
  string decoded = decode(encoded, example_key);
  print("The original is: %s\n", original);
  print("Encoding it with the key: %s\n", example_key);
  print("Gives: %s\n", encoded);
  print("Decoding it by the same key gives: %s\n", decoded);
}
