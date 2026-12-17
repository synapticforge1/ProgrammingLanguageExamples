// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala here runs on Linux (WSL), which has no console screen-buffer read, so it has only the D65 fallback: the program's own copy of the grid.
void main () {
    string[] grid = {
        "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
    };
    foreach (unowned string line in grid) {
        print ("%s\n", line);
    }

    char c = grid[5][2]; // the program's own copy of column 3, row 6
    print ("Character at column 3, row 6 = %c\n", c);
}
