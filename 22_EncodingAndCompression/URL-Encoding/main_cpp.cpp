// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for this toolchain (Qt is not available, so QByteArray::toPercentEncoding is written out by hand). See ATTRIBUTION.md.
#include <cctype>
#include <cstdio>
#include <string>

std::string encode(const std::string &text) {
    static const char *hex = "0123456789ABCDEF";
    std::string out;
    for (unsigned char c : text) {
        if (std::isalnum(c)) {
            out += (char)c;
        } else {
            out += '%';
            out += hex[c >> 4];
            out += hex[c & 15];
        }
    }
    return out;
}

int main() {
    std::puts(encode("http://foo bar/").c_str());
    std::puts(encode("Hello, World! ~-._*'()+ é€").c_str());
    return 0;
}
