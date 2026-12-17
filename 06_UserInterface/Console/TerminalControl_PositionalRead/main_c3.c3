// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Coord { short x; short y; }
struct SmallRect { short left; short top; short right; short bottom; }
struct ConsoleScreenBufferInfo
{
	Coord size;
	Coord cursor_position;
	ushort attributes;
	SmallRect window;
	Coord maximum_window_size;
}

extern fn void* getStdHandle(uint n) @cname("GetStdHandle");
extern fn int getConsoleScreenBufferInfo(void* console, ConsoleScreenBufferInfo* info) @cname("GetConsoleScreenBufferInfo");
extern fn int readConsoleOutputCharacterW(void* console, ushort* buf, uint len, Coord pos, uint* read) @cname("ReadConsoleOutputCharacterW");

fn void main()
{
	String[10] grid = {
		"T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
		"IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
	};
	foreach (line : grid) io::printn(line);

	char c = grid[5][2]; // the program's own copy (D65 fallback)

	// On a real console, read the character back from the screen instead.
	void* console = getStdHandle(0xFFFFFFF5); // STD_OUTPUT_HANDLE (-11)
	ConsoleScreenBufferInfo info;
	if (console != null && getConsoleScreenBufferInfo(console, &info) != 0)
	{
		Coord pos = { 2, (short)(info.cursor_position.y - 10 + 5) }; // column 3, row 6 of the grid
		ushort ch;
		uint len;
		if (readConsoleOutputCharacterW(console, &ch, 1, pos, &len) != 0 && len > 0)
		{
			c = (char)ch;
		}
	}

	io::printfn("Character at column 3, row 6 = %c", c);
}
