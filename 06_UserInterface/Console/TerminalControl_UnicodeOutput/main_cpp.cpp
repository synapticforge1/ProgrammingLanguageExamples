// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
#include <cstdlib>
#include <cstdio>
#include <string>

int main() {
    std::string loc;
    for (const char *name : {"LC_ALL", "LC_CTYPE", "LANG"}) {
        const char *v = std::getenv(name);
        if (v && *v) { loc = v; break; }
    }
    for (char &c : loc) c = (char)std::toupper((unsigned char)c);
    if (loc.find("UTF") == std::string::npos)
        std::fputs("Unicode support is not announced by the locale.\n", stderr);
    std::fputs("\u25b3\n", stdout);
    return 0;
}
