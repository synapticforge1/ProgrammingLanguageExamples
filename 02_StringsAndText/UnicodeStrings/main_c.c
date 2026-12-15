// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code C solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <wchar.h>

/* wchar_t is the standard type for wide chars; what it is internally
 * depends on the compiler (16 bits on Windows, 32 elsewhere; é fits either way).
 */
wchar_t u[] = L"abcdé";

int main(void) {
    /* the last wide character, not the last byte of the UTF-8 source text */
    printf("%d\n", (int)u[wcslen(u) - 1]);
    return 0;
}
