// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for D65: ANSI codes instead of the Windows console API. See ATTRIBUTION.md.
#include <iostream>

int main() {
    bool showCursor = false;
    std::cout << (showCursor ? "\x1b[?25h" : "\x1b[?25l") << "\n"; // hide the cursor
    showCursor = true;
    std::cout << (showCursor ? "\x1b[?25h" : "\x1b[?25l") << "\n"; // show it again
}
