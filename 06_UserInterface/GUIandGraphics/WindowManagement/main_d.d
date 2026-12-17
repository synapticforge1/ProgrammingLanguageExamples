// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through core.sys.windows, on the predefined STATIC window class; D67: the window closes itself after a second.
import core.sys.windows.windows;
import core.thread : Thread;
import core.time : seconds;
import std.stdio;

pragma(lib, "user32");

string tf(int n) { return n != 0 ? "true" : "false"; }

void pump()
{
	MSG msg;
	while (PeekMessageA(&msg, null, 0, 0, PM_REMOVE))
	{
		TranslateMessage(&msg);
		DispatchMessageA(&msg);
	}
}

void main()
{
	HWND hwnd = CreateWindowExA(0, "STATIC", "Universal Window Manager", WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, null, null, null, null);
	if (hwnd is null)
	{
		writeln("Window creation failed");
		return;
	}
	ShowWindow(hwnd, SW_SHOW);
	UpdateWindow(hwnd);
	pump();
	writeln("Window created: Universal Window Manager");

	ShowWindow(hwnd, SW_HIDE);
	writefln("Window hidden: visible=%s", tf(IsWindowVisible(hwnd)));

	ShowWindow(hwnd, SW_SHOW);
	writefln("Window shown: visible=%s", tf(IsWindowVisible(hwnd)));

	ShowWindow(hwnd, SW_MINIMIZE);
	writefln("Window minimized: minimized=%s", tf(IsIconic(hwnd)));

	ShowWindow(hwnd, SW_RESTORE);
	writefln("Window restored: minimized=%s maximized=%s", tf(IsIconic(hwnd)), tf(IsZoomed(hwnd)));

	ShowWindow(hwnd, SW_MAXIMIZE);
	writefln("Window maximized: maximized=%s", tf(IsZoomed(hwnd)));

	ShowWindow(hwnd, SW_RESTORE);
	writefln("Window restored: minimized=%s maximized=%s", tf(IsIconic(hwnd)), tf(IsZoomed(hwnd)));

	RECT r;
	MoveWindow(hwnd, 100, 80, 400, 300, TRUE);
	GetWindowRect(hwnd, &r);
	writefln("Window moved: x=%d y=%d", r.left, r.top);

	MoveWindow(hwnd, 100, 80, 640, 480, TRUE);
	GetWindowRect(hwnd, &r);
	writefln("Window resized: width=%d height=%d", r.right - r.left, r.bottom - r.top);

	pump();
	Thread.sleep(1.seconds);

	DestroyWindow(hwnd);
	pump();
	writefln("Window closed: exists=%s", tf(IsWindow(hwnd)));
}
