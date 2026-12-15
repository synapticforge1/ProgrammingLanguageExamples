// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/*
 * Put no more than m characters from string to standard output.
 *
 * It is worth noting that printf("%*s",width,string) does not limit the number
 * of characters to be printed.
 */
void putm(char* string, size_t m)
{
    while(*string && m--)
        putchar(*string++);
}

int main(void)
{
    char string[] = "abcdefgh";

    int n = 2;
    int m = 3;
    char knownCharacter = 'd';
    char knownSubstring[] = "cd";

    putm(string+n-1, m );                       putchar('\n');
    puts(string+n-1);
    putm(string, strlen(string)-1);             putchar('\n');
    putm(strchr(string, knownCharacter), m );   putchar('\n');
    putm(strstr(string, knownSubstring), m );   putchar('\n');

    return EXIT_SUCCESS;
}
