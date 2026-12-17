// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <windows.h>

@[typedef]
struct C.COORD {
mut:
	X i16
	Y i16
}

@[typedef]
struct C.SMALL_RECT {
	Left   i16
	Top    i16
	Right  i16
	Bottom i16
}

@[typedef]
struct C.CONSOLE_SCREEN_BUFFER_INFO {
	dwCursorPosition C.COORD
	srWindow         C.SMALL_RECT
}

fn C.GetStdHandle(n u32) voidptr
fn C.GetConsoleScreenBufferInfo(h voidptr, info &C.CONSOLE_SCREEN_BUFFER_INFO) int
fn C.ReadConsoleOutputCharacterW(h voidptr, buf &u16, len u32, pos C.COORD, read &u32) int

fn main() {
	grid := [
		'T@4;4G,XIJ',
		'>C+PE0)RM;',
		'JEV6B/8E?H',
		'FSC>41UIGR',
		'V>41JMXMOW',
		'IY0*KH6M;B',
		'-6<UL*>DU7',
		'MZ))<5D:B8',
		'.@UB/P6UQ)',
		'<9HYH)<ZJF',
	]
	for line in grid {
		println(line)
	}

	mut c := grid[5][2] // the program's own copy (D65 fallback)

	// On a real console, read the character back from the screen instead.
	conout := C.GetStdHandle(u32(0xFFFFFFF5)) // STD_OUTPUT_HANDLE (-11)
	mut info := C.CONSOLE_SCREEN_BUFFER_INFO{}
	if C.GetConsoleScreenBufferInfo(conout, &info) != 0 {
		pos := C.COORD{
			X: 2 // column 3
			Y: info.dwCursorPosition.Y - 10 + 5 // row 6 of the grid
		}
		mut ch := u16(0)
		mut len := u32(0)
		if C.ReadConsoleOutputCharacterW(conout, &ch, 1, pos, &len) != 0 && len > 0 {
			c = u8(ch)
		}
	}

	println('Character at column 3, row 6 = ${c.ascii_str()}')
}
