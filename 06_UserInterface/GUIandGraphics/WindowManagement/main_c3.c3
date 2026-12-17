// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through extern declarations, on the predefined STATIC window class; D67: the window closes itself after a second.
module main;
import std::io;
import std::thread;
import std::time;

struct Rect
{
	int left, top, right, bottom;
}

struct Msg
{
	void* hwnd;
	uint message;
	ulong wparam;
	long lparam;
	uint time;
	int pt_x, pt_y;
}

extern fn void* createWindowExA(uint ex, ZString cls, ZString title, uint style, int x, int y, int w, int h, void* parent, void* menu, void* inst, void* param) @cname("CreateWindowExA");
extern fn int showWindow(void* hwnd, int cmd) @cname("ShowWindow");
extern fn int updateWindow(void* hwnd) @cname("UpdateWindow");
extern fn int moveWindow(void* hwnd, int x, int y, int w, int h, int repaint) @cname("MoveWindow");
extern fn int getWindowRect(void* hwnd, Rect* r) @cname("GetWindowRect");
extern fn int isWindowVisible(void* hwnd) @cname("IsWindowVisible");
extern fn int isIconic(void* hwnd) @cname("IsIconic");
extern fn int isZoomed(void* hwnd) @cname("IsZoomed");
extern fn int isWindow(void* hwnd) @cname("IsWindow");
extern fn int destroyWindow(void* hwnd) @cname("DestroyWindow");
extern fn int peekMessageA(Msg* msg, void* hwnd, uint min, uint max, uint remove) @cname("PeekMessageA");
extern fn int translateMessage(Msg* msg) @cname("TranslateMessage");
extern fn long dispatchMessageA(Msg* msg) @cname("DispatchMessageA");

const uint WS_OVERLAPPEDWINDOW = 0x00CF0000;
const int SW_HIDE = 0;
const int SW_MAXIMIZE = 3;
const int SW_SHOW = 5;
const int SW_MINIMIZE = 6;
const int SW_RESTORE = 9;

fn String tf(int n) => n != 0 ? "true" : "false";

fn void pump()
{
	Msg msg;
	while (peekMessageA(&msg, null, 0, 0, 1) != 0)
	{
		translateMessage(&msg);
		dispatchMessageA(&msg);
	}
}

fn void main()
{
	void* hwnd = createWindowExA(0, "STATIC", "Universal Window Manager", WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, null, null, null, null);
	if (hwnd == null)
	{
		io::printn("Window creation failed");
		return;
	}
	showWindow(hwnd, SW_SHOW);
	updateWindow(hwnd);
	pump();
	io::printn("Window created: Universal Window Manager");

	showWindow(hwnd, SW_HIDE);
	io::printfn("Window hidden: visible=%s", tf(isWindowVisible(hwnd)));

	showWindow(hwnd, SW_SHOW);
	io::printfn("Window shown: visible=%s", tf(isWindowVisible(hwnd)));

	showWindow(hwnd, SW_MINIMIZE);
	io::printfn("Window minimized: minimized=%s", tf(isIconic(hwnd)));

	showWindow(hwnd, SW_RESTORE);
	io::printfn("Window restored: minimized=%s maximized=%s", tf(isIconic(hwnd)), tf(isZoomed(hwnd)));

	showWindow(hwnd, SW_MAXIMIZE);
	io::printfn("Window maximized: maximized=%s", tf(isZoomed(hwnd)));

	showWindow(hwnd, SW_RESTORE);
	io::printfn("Window restored: minimized=%s maximized=%s", tf(isIconic(hwnd)), tf(isZoomed(hwnd)));

	Rect r;
	moveWindow(hwnd, 100, 80, 400, 300, 1);
	getWindowRect(hwnd, &r);
	io::printfn("Window moved: x=%d y=%d", r.left, r.top);

	moveWindow(hwnd, 100, 80, 640, 480, 1);
	getWindowRect(hwnd, &r);
	io::printfn("Window resized: width=%d height=%d", r.right - r.left, r.bottom - r.top);

	pump();
	thread::sleep(time::sec(1));

	destroyWindow(hwnd);
	pump();
	io::printfn("Window closed: exists=%s", tf(isWindow(hwnd)));
}
