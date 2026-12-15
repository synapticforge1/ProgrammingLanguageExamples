// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string stripped(unichar[] s, bool ext) {
    var sb = new StringBuilder();
    foreach (unichar c in s) {
        if (31 < c && (ext ? c < 127 : c != 127)) {
            sb.append_unichar(c);
        }
    }
    return sb.str;
}

void main() {
    // the shared test string as code points (a C string cannot hold the NUL)
    unichar[] data = { 8, 'a', 0, 'b', '\n', '\r', 'c', 12, 'd', 0xc3 };
    stdout.printf("%s\n", stripped(data, false));
    stdout.printf("%s\n", stripped(data, true));
}
