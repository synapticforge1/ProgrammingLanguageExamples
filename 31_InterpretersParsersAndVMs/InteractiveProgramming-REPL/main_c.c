// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
#include <stdio.h>

static char *f(char *buf, size_t n, const char *a, const char *b, const char *sep) {
    snprintf(buf, n, "%s%s%s%s", a, sep, sep, b);
    return buf;
}

int main(void) {
    char buf[64];
    printf("%s\n", f(buf, sizeof buf, "Rosetta", "Code", ":"));
    return 0;
}
