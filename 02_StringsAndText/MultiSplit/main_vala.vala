// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string multisplit(string text, string[] sep) {
    var matches = new StringBuilder();
    int lastmatch = 0;
    int i = 0;
    bool first = true;
    while (i < text.length) {
        bool matched = false;
        for (int j = 0; j < sep.length; j++) {
            string s = sep[j];
            if (text.substring(i).has_prefix(s)) {
                if (i > lastmatch) {
                    matches.append_printf("%s'%s'", first ? "" : ", ", text.substring(lastmatch, i - lastmatch));
                    first = false;
                }
                matches.append_printf("%s(%d, %d)", first ? "" : ", ", j, i);
                first = false;
                i += s.length;
                lastmatch = i;
                matched = true;
                break;
            }
        }
        if (!matched) i++;
    }
    if (i > lastmatch) {
        matches.append_printf("%s'%s'", first ? "" : ", ", text.substring(lastmatch, i - lastmatch));
    }
    return "[" + matches.str + "]";
}

void main() {
    print("%s\n", multisplit("a!===b=!=c", { "==", "!=", "=" }));
    print("%s\n", multisplit("a!===b=!=c", { "!=", "==", "=" }));
}
