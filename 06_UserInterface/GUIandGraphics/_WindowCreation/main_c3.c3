// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (Rosetta Code has no C3 solution; D67: a real window through the Win32 API). Task text: GFDL 1.3. See ATTRIBUTION.md.
// user32 is loaded at run time (LoadLibrary), because compile-run links only kernel32 and the C runtime.
module window_creation;
import std::io;

extern fn void* _load_library(char* name) @cname("LoadLibraryA");
extern fn void* _get_proc_address(void* lib, char* name) @cname("GetProcAddress");
extern fn ulong _tick_count() @cname("GetTickCount64");
extern fn void _sleep(uint ms) @cname("Sleep");

alias CreateWindowFn = fn void*(uint ex, char* class_name, char* title, uint style, int x, int y, int w, int h, void* parent, void* menu, void* inst, void* param);
alias GetTextFn = fn int(void* win, char* buf, int n);
alias PeekFn = fn int(void* msg, void* win, uint lo, uint hi, uint remove);
alias DispatchFn = fn long(void* msg);
alias SendFn = fn long(void* win, uint msg, ulong wparam, long lparam);
alias IsWindowFn = fn int(void* win);

fn int main()
{
	void* u32 = _load_library("user32.dll");
	CreateWindowFn create_window = (CreateWindowFn)_get_proc_address(u32, "CreateWindowExA");
	GetTextFn get_text = (GetTextFn)_get_proc_address(u32, "GetWindowTextA");
	PeekFn peek = (PeekFn)_get_proc_address(u32, "PeekMessageA");
	DispatchFn translate = (DispatchFn)_get_proc_address(u32, "TranslateMessage");
	DispatchFn dispatch = (DispatchFn)_get_proc_address(u32, "DispatchMessageA");
	SendFn send = (SendFn)_get_proc_address(u32, "SendMessageA");
	IsWindowFn is_window = (IsWindowFn)_get_proc_address(u32, "IsWindow");

	// STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
	// WS_OVERLAPPEDWINDOW | WS_VISIBLE
	void* win = create_window(0, "STATIC", "Hello", 0x10CF0000, 100, 100, 400, 300, null, null, null, null);
	if (!win)
	{
		io::printn("Window not created");
		return 0;
	}
	char[64] title;
	int n = get_text(win, &title, 64);
	io::printfn("Window created: %s", (String)title[:n]);

	// keep the window open for about a second, handling its messages
	ulong end = _tick_count() + 1000;
	char[64] msg;
	while (_tick_count() < end)
	{
		while (peek(&msg, null, 0, 0, 1) != 0)
		{
			translate(&msg);
			dispatch(&msg);
		}
		_sleep(10);
	}

	send(win, 0x0010, 0, 0);   // WM_CLOSE: the request to close
	io::printn(is_window(win) != 0 ? "Window still open" : "Window closed");
	return 0;
}
