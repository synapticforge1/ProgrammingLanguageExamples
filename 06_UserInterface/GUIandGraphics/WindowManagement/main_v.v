// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through V's C interop, on the predefined STATIC window class; D67: the window closes itself after a second.
import time

#flag windows -luser32
#include <windows.h>

@[typedef]
struct C.RECT {
mut:
	left   int
	top    int
	right  int
	bottom int
}

@[typedef]
struct C.MSG {
	hwnd voidptr
}

fn C.CreateWindowExA(dwExStyle u32, lpClassName &char, lpWindowName &char, dwStyle u32, x int, y int, w int, h int, parent voidptr, menu voidptr, inst voidptr, param voidptr) voidptr
fn C.ShowWindow(hwnd voidptr, cmd int) int
fn C.UpdateWindow(hwnd voidptr) int
fn C.MoveWindow(hwnd voidptr, x int, y int, w int, h int, repaint int) int
fn C.GetWindowRect(hwnd voidptr, r &C.RECT) int
fn C.IsWindowVisible(hwnd voidptr) int
fn C.IsIconic(hwnd voidptr) int
fn C.IsZoomed(hwnd voidptr) int
fn C.IsWindow(hwnd voidptr) int
fn C.DestroyWindow(hwnd voidptr) int
fn C.PeekMessageA(msg &C.MSG, hwnd voidptr, min u32, max u32, remove u32) int
fn C.TranslateMessage(msg &C.MSG) int
fn C.DispatchMessageA(msg &C.MSG) isize

const ws_overlappedwindow = u32(0x00CF0000)
const sw_hide = 0
const sw_maximize = 3
const sw_show = 5
const sw_minimize = 6
const sw_restore = 9

fn pump() {
	msg := C.MSG{}
	for C.PeekMessageA(&msg, unsafe { nil }, 0, 0, 1) != 0 {
		C.TranslateMessage(&msg)
		C.DispatchMessageA(&msg)
	}
}

fn tf(n int) string {
	return if n != 0 { 'true' } else { 'false' }
}

fn main() {
	hwnd := C.CreateWindowExA(0, c'STATIC', c'Universal Window Manager', ws_overlappedwindow, 0, 0, 400, 300,
		unsafe { nil }, unsafe { nil }, unsafe { nil }, unsafe { nil })
	if hwnd == unsafe { nil } {
		println('Window creation failed')
		return
	}
	C.ShowWindow(hwnd, sw_show)
	C.UpdateWindow(hwnd)
	pump()
	println('Window created: Universal Window Manager')

	C.ShowWindow(hwnd, sw_hide)
	println('Window hidden: visible=${tf(C.IsWindowVisible(hwnd))}')

	C.ShowWindow(hwnd, sw_show)
	println('Window shown: visible=${tf(C.IsWindowVisible(hwnd))}')

	C.ShowWindow(hwnd, sw_minimize)
	println('Window minimized: minimized=${tf(C.IsIconic(hwnd))}')

	C.ShowWindow(hwnd, sw_restore)
	println('Window restored: minimized=${tf(C.IsIconic(hwnd))} maximized=${tf(C.IsZoomed(hwnd))}')

	C.ShowWindow(hwnd, sw_maximize)
	println('Window maximized: maximized=${tf(C.IsZoomed(hwnd))}')

	C.ShowWindow(hwnd, sw_restore)
	println('Window restored: minimized=${tf(C.IsIconic(hwnd))} maximized=${tf(C.IsZoomed(hwnd))}')

	mut r := C.RECT{}
	C.MoveWindow(hwnd, 100, 80, 400, 300, 1)
	C.GetWindowRect(hwnd, &r)
	println('Window moved: x=${r.left} y=${r.top}')

	C.MoveWindow(hwnd, 100, 80, 640, 480, 1)
	C.GetWindowRect(hwnd, &r)
	println('Window resized: width=${r.right - r.left} height=${r.bottom - r.top}')

	pump()
	time.sleep(1 * time.second)

	C.DestroyWindow(hwnd)
	pump()
	println('Window closed: exists=${tf(C.IsWindow(hwnd))}')
}
