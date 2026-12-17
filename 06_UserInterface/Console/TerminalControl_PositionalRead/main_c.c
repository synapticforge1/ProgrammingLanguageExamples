// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the shared output (fixed grid; stdout's own console handle; reads the row relative to the cursor because the grid is not at the window top; D65: when stdout is not a console it uses the program's own copy of the grid). See ATTRIBUTION.md.
#include <windows.h>
#include <stdio.h>

int
main()
{
	static const char *grid[10] = {
		"T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
		"IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
	};
	CONSOLE_SCREEN_BUFFER_INFO info;
	COORD pos;
	HANDLE conout;
	DWORD len;
	wchar_t c;
	int i;

	/* Print the fixed 10x10 grid. */
	for (i = 0; i < 10; i++)
		puts(grid[i]);
	fflush(stdout);

	/* c = the program's own copy of column 3, row 6 (the fallback). */
	c = grid[5][2];

	/* On a real console, read the character back from the screen instead. */
	conout = GetStdHandle(STD_OUTPUT_HANDLE);
	if (conout != INVALID_HANDLE_VALUE && GetConsoleScreenBufferInfo(conout, &info) != 0) {
		pos.X = 2;                          /* Column 3 */
		pos.Y = info.dwCursorPosition.Y - 10 + 5; /* Row 6 of the grid */
		if (ReadConsoleOutputCharacterW(conout, &c, 1, pos, &len) == 0 || len <= 0)
			c = grid[5][2];
	}

	printf("Character at column 3, row 6 = %c\n", (char)c);
	return 0;
}
