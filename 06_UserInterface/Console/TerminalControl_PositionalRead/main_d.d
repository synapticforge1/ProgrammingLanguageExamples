// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import core.sys.windows.windows;

void main() {
    string[10] grid = [
        "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
    ];
    foreach (line; grid)
        writeln(line);
    stdout.flush();

    wchar c = grid[5][2]; // the program's own copy (D65 fallback)

    // On a real console, read the character back from the screen instead.
    HANDLE conout = GetStdHandle(STD_OUTPUT_HANDLE);
    CONSOLE_SCREEN_BUFFER_INFO info;
    if (conout != INVALID_HANDLE_VALUE && GetConsoleScreenBufferInfo(conout, &info) != 0) {
        COORD pos;
        pos.X = 2;                                 // column 3
        pos.Y = cast(short)(info.dwCursorPosition.Y - 10 + 5); // row 6 of the grid
        DWORD len;
        wchar ch;
        if (ReadConsoleOutputCharacterW(conout, &ch, 1, pos, &len) != 0 && len > 0)
            c = ch;
    }

    writefln("Character at column 3, row 6 = %s", cast(char) c);
}
