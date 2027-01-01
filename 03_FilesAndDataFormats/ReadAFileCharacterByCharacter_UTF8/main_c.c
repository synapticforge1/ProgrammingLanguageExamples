/* Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8 */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
/* Changed from the RC code: a UTF-8 locale is named (the empty string is not UTF-8 on Windows) and the file is opened with ccs=UTF-8. */
/* Changed (D99): a missing file prints a message (it crashed). */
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
    /* Note (Windows, macOS and Linux): the name of a UTF-8 locale differs by system, so the known names are tried. */
    const char *names[] = { ".UTF-8", "C.UTF-8", "en_US.UTF-8" };
    char *locale = NULL;
    for (int i = 0; i < 3 && locale == NULL; i++)
        locale = setlocale(LC_ALL, names[i]);
    if (locale == NULL) { fprintf(stderr, "no UTF-8 locale\n"); return EXIT_FAILURE; }
    FILE *in = fopen("rsc/input.txt", "r, ccs=UTF-8");
    if (in == NULL) { fprintf(stderr, "cannot open rsc/input.txt\n"); return EXIT_FAILURE; }

    wint_t c;
    while ((c = fgetwc(in)) != WEOF) {
        putwchar(c);
        putwchar(L'\n');
    }
    fclose(in);

    return EXIT_SUCCESS;
}
