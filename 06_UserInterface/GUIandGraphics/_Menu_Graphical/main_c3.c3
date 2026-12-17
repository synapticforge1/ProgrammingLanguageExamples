// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through extern functions; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
module menu;
import std::io;

struct Msg
{
	void* hwnd;
	uint message;
	ulong wparam;
	long lparam;
	uint time;
	int x, y;
}

extern fn void* createWindowExW(uint, ushort*, ushort*, uint, int, int, int, int, void*, void*, void*, void*) @cname("CreateWindowExW");
extern fn void* createMenu() @cname("CreateMenu");
extern fn void* createPopupMenu() @cname("CreatePopupMenu");
extern fn int appendMenuW(void*, uint, ulong, ushort*) @cname("AppendMenuW");
extern fn int setMenu(void*, void*) @cname("SetMenu");
extern fn int getMenuItemCount(void*) @cname("GetMenuItemCount");
extern fn int getMenuStringW(void*, uint, ushort*, int, uint) @cname("GetMenuStringW");
extern fn int showWindow(void*, int) @cname("ShowWindow");
extern fn int postMessageW(void*, uint, ulong, long) @cname("PostMessageW");
extern fn int peekMessageW(Msg*, void*, uint, uint, uint) @cname("PeekMessageW");
extern fn int destroyWindow(void*) @cname("DestroyWindow");
extern fn int isWindow(void*) @cname("IsWindow");
extern fn void sleepMs(uint) @cname("Sleep");

// UTF-16 copy of an ASCII string, zero-terminated
fn ushort[80] wide(String s)
{
	ushort[80] w;
	foreach (i, c : s) w[i] = (ushort)c;
	return w;
}

fn String menuString(void* popup, uint id)
{
	ushort[64] buf;
	int n = getMenuStringW(popup, id, &buf, 64, 0);
	char[64] b;
	for (int i = 0; i < n; i++) b[i] = (char)buf[i];
	return ((String)b[:n]).copy(mem);
}

fn void main()
{
	String[] labels = { "1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit" };
	ushort[80] cls = wide("STATIC");
	ushort[80] title = wide("M E N U");
	void* hwnd = createWindowExW(0, &cls, &title, 0x10CF0000, 100, 100, 500, 450, null, null, null, null);
	void* bar = createMenu();
	void* popup = createPopupMenu();
	foreach (i, l : labels)
	{
		ushort[80] w = wide(l);
		appendMenuW(popup, 0, (ulong)(i + 1), &w);
	}
	appendMenuW(bar, 0x10, (ulong)(iptr)popup, &title);
	setMenu(hwnd, bar);
	showWindow(hwnd, 5);
	io::printn("Window created: M E N U");

	io::printfn("Menu items: %d", getMenuItemCount(popup));
	for (uint i = 1; i <= 5; i++) io::printn(menuString(popup, i));

	// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
	postMessageW(hwnd, 0x0111, 3, 0);
	Msg msg;
	while (true)
	{
		if (peekMessageW(&msg, null, 0, 0, 1) != 0 && msg.message == 0x0111) break;
	}
	String text = menuString(popup, (uint)msg.wparam);
	io::printfn("Menu item invoked: %d", (int)msg.wparam);
	io::printfn("You chose : %s", text[3..]);

	sleepMs(1000);
	destroyWindow(hwnd);
	io::printn(isWindow(hwnd) != 0 ? "Window open" : "Window closed");
}
