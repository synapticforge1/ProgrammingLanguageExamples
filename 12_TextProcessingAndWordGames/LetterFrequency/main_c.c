// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

int main(void) {
    /* declare array */
    int frequency[26];
    int ch;
    FILE* txt_file = fopen("rsc/unixdict.txt", "rt");
    if (!txt_file) { fprintf(stderr, "cannot open rsc/unixdict.txt\n"); return 1; }

    /* init the freq table: */
    for (ch = 0; ch < 26; ch++)
        frequency[ch] = 0;

    while (1) {
        ch = fgetc(txt_file);
        if (ch == EOF) break; /* end of file or read error.  EOF is typically -1 */

        /* assuming ASCII; "letters" means "a to z" */
        if ('a' <= ch && ch <= 'z')      /* lower case */
            frequency[ch-'a']++;
        else if ('A' <= ch && ch <= 'Z') /* upper case */
            frequency[ch-'A']++;
    }
    fclose(txt_file);

    for (ch = 0; ch < 26; ch++)
        printf("%c=%d\n", 'a' + ch, frequency[ch]);
    return 0;
}
