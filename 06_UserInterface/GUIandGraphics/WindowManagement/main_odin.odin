// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through core:sys/windows, on the predefined STATIC window class; D67: the window closes itself after a second.
package main

import "core:fmt"
import "core:time"
import win "core:sys/windows"

tf :: proc(b: win.BOOL) -> string {
	return "true" if b != false else "false"
}

pump :: proc() {
	msg: win.MSG
	for win.PeekMessageW(&msg, nil, 0, 0, win.PM_REMOVE) {
		win.TranslateMessage(&msg)
		win.DispatchMessageW(&msg)
	}
}

main :: proc() {
	hwnd := win.CreateWindowExW(0, win.L("STATIC"), win.L("Universal Window Manager"), win.WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, nil, nil, nil, nil)
	if hwnd == nil {
		fmt.println("Window creation failed")
		return
	}
	win.ShowWindow(hwnd, win.SW_SHOW)
	win.UpdateWindow(hwnd)
	pump()
	fmt.println("Window created: Universal Window Manager")

	win.ShowWindow(hwnd, win.SW_HIDE)
	fmt.printfln("Window hidden: visible=%s", tf(win.IsWindowVisible(hwnd)))

	win.ShowWindow(hwnd, win.SW_SHOW)
	fmt.printfln("Window shown: visible=%s", tf(win.IsWindowVisible(hwnd)))

	win.ShowWindow(hwnd, win.SW_MINIMIZE)
	fmt.printfln("Window minimized: minimized=%s", tf(win.IsIconic(hwnd)))

	win.ShowWindow(hwnd, win.SW_RESTORE)
	fmt.printfln("Window restored: minimized=%s maximized=%s", tf(win.IsIconic(hwnd)), tf(win.IsZoomed(hwnd)))

	win.ShowWindow(hwnd, win.SW_MAXIMIZE)
	fmt.printfln("Window maximized: maximized=%s", tf(win.IsZoomed(hwnd)))

	win.ShowWindow(hwnd, win.SW_RESTORE)
	fmt.printfln("Window restored: minimized=%s maximized=%s", tf(win.IsIconic(hwnd)), tf(win.IsZoomed(hwnd)))

	r: win.RECT
	win.MoveWindow(hwnd, 100, 80, 400, 300, true)
	win.GetWindowRect(hwnd, &r)
	fmt.printfln("Window moved: x=%d y=%d", r.left, r.top)

	win.MoveWindow(hwnd, 100, 80, 640, 480, true)
	win.GetWindowRect(hwnd, &r)
	fmt.printfln("Window resized: width=%d height=%d", r.right - r.left, r.bottom - r.top)

	pump()
	time.sleep(time.Second)

	win.DestroyWindow(hwnd)
	pump()
	fmt.printfln("Window closed: exists=%s", tf(win.IsWindow(hwnd)))
}
