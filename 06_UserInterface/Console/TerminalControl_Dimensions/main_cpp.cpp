// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <windows.h>
#include <iostream>

int main() {
    short rows = 25;
    short columns = 80; // fallback when stdout is not a console (D65)
    CONSOLE_SCREEN_BUFFER_INFO info;
    HANDLE console = GetStdHandle(STD_OUTPUT_HANDLE);
    if (console != INVALID_HANDLE_VALUE && GetConsoleScreenBufferInfo(console, &info) != 0) {
        columns = info.srWindow.Right - info.srWindow.Left + 1;
        rows = info.srWindow.Bottom - info.srWindow.Top + 1;
    }
    std::cout << "(" << columns << ", " << rows << ")\n";
    return 0;
}
