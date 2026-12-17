// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 controls through core:sys/windows (D67); the program fills the fields itself, reads them back and closes
// the window after about one second.
package main

import "core:fmt"
import "core:strconv"
import "core:time"
import win32 "core:sys/windows"

make_ctl :: proc(style: win32.DWORD, cls, text: string, x, y, w, h: i32, parent: win32.HWND) -> win32.HWND {
	return win32.CreateWindowExW(0, win32.utf8_to_wstring(cls), win32.utf8_to_wstring(text), style, x, y, w, h, parent, nil, nil, nil)
}

read_back :: proc(h: win32.HWND) -> string {
	buf: [256]u16
	n := win32.GetWindowTextW(h, &buf[0], 256)
	s, _ := win32.utf16_to_utf8(buf[:n])
	return s
}

main :: proc() {
	child: win32.DWORD = win32.WS_CHILD | win32.WS_VISIBLE
	win := make_ctl(win32.WS_OVERLAPPEDWINDOW | win32.WS_VISIBLE, "STATIC", "Insert values", 100, 100, 360, 180, nil)
	make_ctl(child, "STATIC", "Insert a string", 10, 14, 110, 22, win)
	entry := make_ctl(child | win32.WS_BORDER | win32.ES_AUTOHSCROLL, "EDIT", "", 130, 10, 200, 24, win)
	make_ctl(child, "STATIC", "Insert 75000", 10, 50, 110, 22, win)
	spin := make_ctl(child | win32.WS_BORDER | win32.ES_NUMBER, "EDIT", "", 130, 46, 200, 24, win)
	make_ctl(child, "BUTTON", "Ok", 130, 86, 80, 28, win)
	fmt.println("Window created")

	// The program fills the controls itself (no human at the keyboard).
	win32.SetWindowTextW(entry, win32.L("Hello, World"))
	win32.SetWindowTextW(spin, win32.L("75000"))
	win32.ShowWindow(win, win32.SW_SHOW)

	// Keep the window on screen and serviced for about one second.
	start := time.tick_now()
	for time.duration_milliseconds(time.tick_since(start)) < 1000 {
		msg: win32.MSG
		for win32.PeekMessageW(&msg, nil, 0, 0, win32.PM_REMOVE) {
			win32.TranslateMessage(&msg)
			win32.DispatchMessageW(&msg)
		}
		win32.MsgWaitForMultipleObjects(0, nil, false, 20, win32.QS_ALLINPUT)
	}

	// Read the controls back.
	fmt.println("String entered:", read_back(entry))
	v, _ := strconv.parse_int(read_back(spin))
	fmt.println("Integer entered:", v)

	win32.DestroyWindow(win)
	fmt.println("Window closed")
}
