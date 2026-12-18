/* Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8 */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
/* Changed from the RC code: the locale is ".UTF-8" (the empty string is not UTF-8 on Windows) and the file is opened with ccs=UTF-8. */
#include <stdio.h>
#include <wchar.h>
#include <stdlib.h>
#include <locale.h>

int main(void)
{
    /* If your native locale doesn't use UTF-8 encoding 
     * you need to replace the locale name with a
     * locale like "en_US.utf8"
     */
    char *locale = setlocale(LC_ALL, ".UTF-8");
    FILE *in = fopen("rsc/input.txt", "r, ccs=UTF-8");

    wint_t c;
    while ((c = fgetwc(in)) != WEOF) {
        putwchar(c);
        putwchar(L'\n');
    }
    fclose(in);

    return EXIT_SUCCESS;
}
