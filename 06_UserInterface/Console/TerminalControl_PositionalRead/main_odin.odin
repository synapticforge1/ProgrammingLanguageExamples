// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import win "core:sys/windows"

foreign import kernel32 "system:Kernel32.lib"

@(default_calling_convention = "system")
foreign kernel32 {
	ReadConsoleOutputCharacterW :: proc(hConsoleOutput: win.HANDLE, lpCharacter: win.LPWSTR, nLength: win.DWORD, dwReadCoord: win.COORD, lpNumberOfCharsRead: win.LPDWORD) -> win.BOOL ---
}

main :: proc() {
	grid := [10]string{
		"T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
		"IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF",
	}
	for line in grid {
		fmt.println(line)
	}

	c := rune(grid[5][2]) // the program's own copy (D65 fallback)

	// On a real console, read the character back from the screen instead.
	conout := win.GetStdHandle(win.STD_OUTPUT_HANDLE)
	info: win.CONSOLE_SCREEN_BUFFER_INFO
	if conout != win.INVALID_HANDLE_VALUE && win.GetConsoleScreenBufferInfo(conout, &info) != false {
		pos := win.COORD{2, info.dwCursorPosition.Y - 10 + 5} // column 3, row 6 of the grid
		ch: win.WCHAR
		length: win.DWORD
		if ReadConsoleOutputCharacterW(conout, &ch, 1, pos, &length) != false && length > 0 {
			c = rune(ch)
		}
	}

	fmt.printf("Character at column 3, row 6 = %c\n", c)
}
