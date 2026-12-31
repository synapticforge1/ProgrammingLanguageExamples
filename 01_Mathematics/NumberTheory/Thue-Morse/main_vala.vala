// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string m = "0";
    print("%s\n", m);
    for (int i = 0; i < 6; i++) {
        var flipped = new StringBuilder();
        for (int j = 0; j < m.length; j++) {
            flipped.append_c(m[j] == '0' ? '1' : '0');
        }
        m = m + flipped.str;
        print("%s\n", m);
    }
}
