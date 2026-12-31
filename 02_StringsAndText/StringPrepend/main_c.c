// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

int main(void)
{
    char str[100] = "12345678";
    char *cstr = "0";
    char *dup;
    sprintf(str, "%s%s", cstr, (dup = strdup(str)));
    free(dup);
    printf("%s\n", str);
    return 0;
}
