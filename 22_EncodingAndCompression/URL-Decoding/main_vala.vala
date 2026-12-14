// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int hexval(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

string? decode(string s) {
    var sb = new StringBuilder();
    int i = 0;
    while (i < s.length) {
        char c = (char) s[i];
        if (c == '+') {
            c = ' ';
        } else if (c == '%') {
            if (i + 2 >= s.length) return null;
            int h = hexval((char) s[i + 1]);
            int l = hexval((char) s[i + 2]);
            if (h < 0 || l < 0) return null;
            c = (char) (h * 16 + l);
            i += 2;
        }
        sb.append_c(c);
        i++;
    }
    return sb.str;
}

void main() {
    string[] urls = { "http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35" };
    foreach (string url in urls) {
        string? decoded = decode(url);
        print("%s\n", decoded != null ? decoded : "bad string");
    }
}
