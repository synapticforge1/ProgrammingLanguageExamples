// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is an atexit handler; exit(0) runs it, so the line after exit never prints.
#include <stdio.h>
#include <stdlib.h>

static void cleanup(void) {
    puts("Cleanup: exit handler ran");
}

int main(void) {
    int problem = 1;
    atexit(cleanup);
    puts("The program is running");
    if (problem) {
        puts("A problem occurred: exiting early with status 0");
        exit(0);
    }
    puts("This line won't be printed");
    return 0;
}
