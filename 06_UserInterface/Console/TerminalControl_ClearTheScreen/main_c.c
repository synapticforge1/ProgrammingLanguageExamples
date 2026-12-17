// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Adapted from the Rosetta Code C solution (GFDL 1.3) (D65: ANSI codes for clear-screen and cursor-home, no wait or system call). See ATTRIBUTION.md.
#include <stdio.h>

void cls(void) {
    printf("\33[2J\33[H");
}

int main(void) {
    cls();
    return 0;
}
