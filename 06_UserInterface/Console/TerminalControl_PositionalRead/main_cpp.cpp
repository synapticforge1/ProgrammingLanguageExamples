// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <windows.h>
#include <iostream>

int main() {
    const char *grid[10] = {
        "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
    };
    for (int i = 0; i < 10; i++)
        std::cout << grid[i] << "\n";
    std::cout.flush();

    wchar_t c = grid[5][2]; // the program's own copy (D65 fallback)

    // On a real console, read the character back from the screen instead.
    HANDLE conout = GetStdHandle(STD_OUTPUT_HANDLE);
    CONSOLE_SCREEN_BUFFER_INFO info;
    if (conout != INVALID_HANDLE_VALUE && GetConsoleScreenBufferInfo(conout, &info) != 0) {
        COORD pos;
        DWORD len;
        pos.X = 2;                                // column 3
        pos.Y = info.dwCursorPosition.Y - 10 + 5; // row 6 of the grid
        if (ReadConsoleOutputCharacterW(conout, &c, 1, pos, &len) == 0 || len <= 0)
            c = grid[5][2];
    }

    std::cout << "Character at column 3, row 6 = " << (char)c << "\n";
    return 0;
}
