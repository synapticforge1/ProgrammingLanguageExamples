// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string remove_comments(string line, string sep) {
    string result = line;
    for (int k = 0; k < sep.length; k++) {
        int i = result.index_of_char(sep[k]);
        if (i >= 0) {
            result = result.substring(0, i);
        }
    }
    return result.strip();
}

void main() {
    print("%s\n", remove_comments("apples ; pears # and bananas", ";#"));
    print("%s\n", remove_comments("apples ; pears # and bananas", "!"));
}
