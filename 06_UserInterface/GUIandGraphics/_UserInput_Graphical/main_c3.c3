// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 controls through extern functions (D67); the program fills the fields itself, reads them back and closes
// the window after about one second.
module userinput;
import std::io;

alias Hwnd = void*;
struct Msg {
	Hwnd hwnd;
	uint message;
	usz wparam;
	sz lparam;
	uint time;
	int x;
	int y;
	uint private;
}

extern fn Hwnd create_window(uint ex, ushort* cls, ushort* text, uint style, int x, int y, int w, int h, Hwnd parent, Hwnd menu, Hwnd inst, Hwnd param) @cname("CreateWindowExW");
extern fn int set_text(Hwnd h, ushort* text) @cname("SetWindowTextW");
extern fn int get_text(Hwnd h, ushort* buf, int n) @cname("GetWindowTextW");
extern fn int show_window(Hwnd h, int cmd) @cname("ShowWindow");
extern fn int destroy_window(Hwnd h) @cname("DestroyWindow");
extern fn int peek_message(Msg* m, Hwnd h, uint lo, uint hi, uint remove) @cname("PeekMessageW");
extern fn int translate_message(Msg* m) @cname("TranslateMessage");
extern fn sz dispatch_message(Msg* m) @cname("DispatchMessageW");
extern fn uint msg_wait(uint n, void* handles, int all, uint ms, uint mask) @cname("MsgWaitForMultipleObjects");
extern fn uint tick_count() @cname("GetTickCount");

const uint WS_CHILD = 0x40000000;
const uint WS_VISIBLE = 0x10000000;
const uint WS_BORDER = 0x00800000;
const uint WS_OVERLAPPEDWINDOW = 0x00CF0000;
const uint ES_AUTOHSCROLL = 0x80;
const uint ES_NUMBER = 0x2000;

fn ushort[] wide(String s)
{
	ushort[] out = mem::talloc_array(ushort, s.len + 1);
	foreach (i, c : s) out[i] = (ushort)c;
	out[s.len] = 0;
	return out;
}

fn Hwnd make(uint style, String cls, String text, int x, int y, int w, int h, Hwnd parent)
{
	return create_window(0, wide(cls).ptr, wide(text).ptr, style, x, y, w, h, parent, null, null, null);
}

fn String read_back(Hwnd h)
{
	ushort[256] buf;
	int n = get_text(h, &buf, 256);
	char[] out = mem::talloc_array(char, (usz)n + 1);
	for (int i = 0; i < n; i++) out[i] = (char)buf[i];
	return (String)out[:n];
}

fn int main()
{
	uint child = WS_CHILD | WS_VISIBLE;
	Hwnd win = make(WS_OVERLAPPEDWINDOW | WS_VISIBLE, "STATIC", "Insert values", 100, 100, 360, 180, null);
	make(child, "STATIC", "Insert a string", 10, 14, 110, 22, win);
	Hwnd entry = make(child | WS_BORDER | ES_AUTOHSCROLL, "EDIT", "", 130, 10, 200, 24, win);
	make(child, "STATIC", "Insert 75000", 10, 50, 110, 22, win);
	Hwnd spin = make(child | WS_BORDER | ES_NUMBER, "EDIT", "", 130, 46, 200, 24, win);
	make(child, "BUTTON", "Ok", 130, 86, 80, 28, win);
	io::printn("Window created");

	// The program fills the controls itself (no human at the keyboard).
	set_text(entry, wide("Hello, World").ptr);
	set_text(spin, wide("75000").ptr);
	show_window(win, 5);

	// Keep the window on screen and serviced for about one second.
	uint start = tick_count();
	while (tick_count() - start < 1000)
	{
		Msg msg;
		while (peek_message(&msg, null, 0, 0, 1) != 0)
		{
			translate_message(&msg);
			dispatch_message(&msg);
		}
		msg_wait(0, null, 0, 20, 0x04FF);
	}

	// Read the controls back.
	io::printfn("String entered: %s", read_back(entry));
	io::printfn("Integer entered: %d", read_back(spin).to_int()!!);

	destroy_window(win);
	io::printn("Window closed");
	return 0;
}
