// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// C is statically typed: example1 cannot refer to a string later, so a second variable holds "goodbye".
#include <stdio.h>
#include <stdbool.h>

int main(void) {
    int example1 = 3;                   // RC: int j;  short b1 = 2500;
    double example2 = 3.0;              // RC: double double1, double2, double3;
    bool example3 = true;
    const char *example4 = "hello";     // RC: const char * mytext = "The C Language";
    printf("%d %.1f %s %s\n", example1, example2, example3 ? "True" : "False", example4);

    const char *example1_text = "goodbye";
    printf("%s %.1f %s %s\n", example1_text, example2, example3 ? "True" : "False", example4);
    return 0;
}
