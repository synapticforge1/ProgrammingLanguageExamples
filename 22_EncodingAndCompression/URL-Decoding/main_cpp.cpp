// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_c.c (the Rosetta Code C++ solution needs the Poco library, which is not installed). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <iostream>
#include <string>

static int hexval(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

// Returns false on a malformed escape.
bool decode(const std::string& s, std::string& out) {
    out.clear();
    for (size_t i = 0; i < s.size(); i++) {
        char c = s[i];
        if (c == '+') c = ' ';
        else if (c == '%') {
            if (i + 2 >= s.size()) return false;
            int h = hexval(s[i + 1]), l = hexval(s[i + 2]);
            if (h < 0 || l < 0) return false;
            c = (char)(h * 16 + l);
            i += 2;
        }
        out += c;
    }
    return true;
}

int main() {
    std::string decoded;
    for (const char* e : {"http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"})
        std::cout << (decode(std::string(e), decoded) ? decoded : "bad string") << std::endl;
    return 0;
}
