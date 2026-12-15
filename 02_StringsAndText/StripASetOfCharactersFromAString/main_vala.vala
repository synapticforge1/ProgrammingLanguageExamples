// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string strip_chars(string str, string chars) {
    var sb = new StringBuilder();
    for (int i = 0; i < str.length; i++) {
        if (chars.index_of_char(str[i]) < 0)
            sb.append_c(str[i]);
    }
    return sb.str;
}

void main() {
    print("%s\n", strip_chars("She was a soul stripper. She took my heart!", "aei"));
}
