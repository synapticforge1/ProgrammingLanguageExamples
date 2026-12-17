// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void)
{
    // Get the number from stdin
    char buf[BUFSIZ];
    printf("Enter a Number: ");
    fflush(stdout);
    if (fgets(buf, sizeof(buf), stdin) == NULL) buf[0] = '\0';
    char *end;
    long num = strtol(buf, &end, 10);
    while (*end == ' ' || *end == '\t' || *end == '\r' || *end == '\n') end++;
    if (end == buf || *end != '\0')
    {
        printf("Error: Please enter a valid integer for the number.\n");
        return EXIT_SUCCESS;
    }

    // Get a string from stdin
    char str[BUFSIZ];
    printf("Enter a String: ");
    fflush(stdout);
    if (fgets(str, sizeof(str), stdin) == NULL) str[0] = '\0';
    str[strcspn(str, "\r\n")] = '\0';

    printf("\n--- Results ---\nYour input:\n %ld %s\n", num, str);
    return EXIT_SUCCESS;
}
