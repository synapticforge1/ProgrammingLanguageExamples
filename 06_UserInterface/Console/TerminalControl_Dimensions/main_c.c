// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the shared output (the Windows console version; D65: when stdout is not a console it prints the fallback 80 x 25). See ATTRIBUTION.md.
#include <windows.h>
#include <stdio.h>

int
main()
{
	HANDLE console;
	CONSOLE_SCREEN_BUFFER_INFO info;
	short rows = 25;
	short columns = 80;

	/* The console screen buffer of stdout; a pipe or file gives no size, so keep the fallback. */
	console = GetStdHandle(STD_OUTPUT_HANDLE);
	if (console != INVALID_HANDLE_VALUE && GetConsoleScreenBufferInfo(console, &info) != 0) {
		/* Calculate the size of the console window. */
		columns = info.srWindow.Right - info.srWindow.Left + 1;
		rows = info.srWindow.Bottom - info.srWindow.Top + 1;
	}

	printf("(%d, %d)\n", columns, rows);

	return 0;
}
