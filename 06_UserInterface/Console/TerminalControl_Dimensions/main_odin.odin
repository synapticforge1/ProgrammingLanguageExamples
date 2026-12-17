// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import win "core:sys/windows"

main :: proc() {
	columns, rows := 80, 25 // fallback when stdout is not a console (D65)
	info: win.CONSOLE_SCREEN_BUFFER_INFO
	console := win.GetStdHandle(win.STD_OUTPUT_HANDLE)
	if console != win.INVALID_HANDLE_VALUE && win.GetConsoleScreenBufferInfo(console, &info) != false {
		columns = int(info.srWindow.Right - info.srWindow.Left) + 1
		rows = int(info.srWindow.Bottom - info.srWindow.Top) + 1
	}
	fmt.printf("(%d, %d)\n", columns, rows)
}
