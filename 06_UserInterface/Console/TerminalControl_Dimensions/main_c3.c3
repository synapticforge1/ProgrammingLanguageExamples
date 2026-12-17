// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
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

fn void main()
{
	int columns = 80; // fallback when stdout is not a console (D65)
	int rows = 25;
	ConsoleScreenBufferInfo info;
	void* console = getStdHandle(0xFFFFFFF5); // STD_OUTPUT_HANDLE (-11)
	if (console != null && getConsoleScreenBufferInfo(console, &info) != 0)
	{
		columns = info.window.right - info.window.left + 1;
		rows = info.window.bottom - info.window.top + 1;
	}
	io::printfn("(%d, %d)", columns, rows);
}
