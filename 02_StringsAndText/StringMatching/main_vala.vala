// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
string tf(bool b) {
    return b ? "True" : "False";
}

void main() {
    string s1 = "abracadabra";
    string s2 = "abra";
    stdout.printf("%s begins with %s: %s\n", s1, s2, tf(s1.has_prefix(s2)));
    stdout.printf("%s ends with %s: %s\n", s1, s2, tf(s1.has_suffix(s2)));
    if (s2 in s1) {
        var indices = new StringBuilder();
        int loc = s1.index_of(s2);
        while (loc != -1) {
            if (indices.len > 0) {
                indices.append(", ");
            }
            indices.append(loc.to_string());
            loc = s1.index_of(s2, loc + 1);
        }
        stdout.printf("%s contains %s at these indices: %s\n", s1, s2, indices.str);
    } else {
        stdout.printf("%s does not contain %s.\n", s1, s2);
    }
}
