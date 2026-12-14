// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define decrypt_rot(x, y) rot((26-x), y)

void rot(int c, char *str)
{
    int l = strlen(str);

    const char* alpha_low  = "abcdefghijklmnopqrstuvwxyz";
    const char* alpha_high = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

    char subst;  /* substitution character */
    int idx;     /* index */
    int i;       /* loop var */

    for (i = 0; i < l; i++)  /* for each letter in string */
    {
        if (0 == isalpha((unsigned char)str[i])) continue;  /* not alphabet character */

        idx = ((tolower((unsigned char)str[i]) - 'a') + c) % 26;  /* compute index */

        if (isupper((unsigned char)str[i]))
            subst = alpha_high[idx];
        else
            subst = alpha_low[idx];

        str[i] = subst;
    }
}

int main(int argc, char** argv)
{
    char hi[] = "HI";
    rot(2, hi);
    printf("%s\n", hi);
    strcpy(hi, "HI");
    rot(20, hi);
    printf("%s\n", hi);

    char str[] = "The quick brown fox jumped over the lazy dogs";
    printf("%s\n", str);
    rot(11, str);
    printf("%s\n", str);
    decrypt_rot(11, str);
    printf("%s\n", str);

    return 0;
}
