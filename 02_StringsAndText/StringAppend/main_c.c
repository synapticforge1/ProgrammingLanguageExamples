// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

int main(void)
{
    char str[24] = "12345678";
    char *cstr = "9!";

    /* the buffer must have room for the appended text */
    if (sizeof(str) > strlen(str) + strlen(cstr)) {
        strcat(str, cstr);
        printf("%s\n", str);
    }
    return 0;
}
