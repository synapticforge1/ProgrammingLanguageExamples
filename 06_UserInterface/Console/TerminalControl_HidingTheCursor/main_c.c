/* Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
 * Adapted from the Rosetta Code C solution (GFDL 1.3), updated for D65: ANSI codes instead of curses (no curs_set, no sleeps). See ATTRIBUTION.md. */
#include <stdio.h>

int main(void) {
    printf("\x1b[?25l\n"); /* hide the cursor */
    printf("\x1b[?25h\n"); /* show it again */
    return 0;
}
