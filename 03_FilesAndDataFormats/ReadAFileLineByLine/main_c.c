// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (fgets on the file; getline is not declared by this toolchain's Windows libc). See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>
#include <ctype.h>

/* BUFSIZE is a max size of line plus 1. */
#define BUFSIZE 1024

int main(void)
{
    static char buffer[BUFSIZE];
    FILE *stream = fopen("rsc/input.txt", "r");
    if (stream == NULL)
        return 1;

    /* Never use gets() instead of fgets(), because gets() is a really unsafe function. */
    while (fgets(buffer, BUFSIZE, stream)) {
        /* strip leading and trailing white space, as main_py does */
        char *s = buffer;
        while (isspace((unsigned char)*s)) s++;
        char *e = s + strlen(s);
        while (e > s && isspace((unsigned char)e[-1])) e--;
        printf("%.*s\n", (int)(e - s), s);
    }

    fclose(stream);
    return 0;
}
