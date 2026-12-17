// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for this toolchain (D67: Win32 controls through C interop; the RC solution uses the ui module, which is not installed). See ATTRIBUTION.md.
// The RC layout (a string field, a number field and a button, titled "Input Info" there) is kept as Win32 controls.
// The program fills the fields itself, reads them back, prints what it read and closes the window after about one second.
#flag windows -luser32
#include <windows.h>

fn C.CreateWindowExW(ex u32, cls &u16, text &u16, style u32, x int, y int, w int, h int, parent voidptr, menu voidptr, inst voidptr, param voidptr) voidptr
fn C.SetWindowTextW(h voidptr, text &u16) int
fn C.GetWindowTextW(h voidptr, buf &u16, n int) int
fn C.ShowWindow(h voidptr, cmd int) int
fn C.DestroyWindow(h voidptr) int
fn C.PeekMessageW(m voidptr, h voidptr, lo u32, hi u32, remove u32) int
fn C.TranslateMessage(m voidptr) int
fn C.DispatchMessageW(m voidptr) isize
fn C.MsgWaitForMultipleObjects(n u32, handles voidptr, all int, ms u32, mask u32) u32
fn C.GetTickCount() u32

const ws_child = u32(0x40000000)
const ws_visible = u32(0x10000000)
const ws_border = u32(0x00800000)
const ws_overlappedwindow = u32(0x00CF0000)
const es_autohscroll = u32(0x80)
const es_number = u32(0x2000)

fn make(style u32, cls string, text string, x int, y int, w int, h int, parent voidptr) voidptr {
	return C.CreateWindowExW(0, cls.to_wide(), text.to_wide(), style, x, y, w, h, parent, unsafe { nil }, unsafe { nil }, unsafe { nil })
}

fn read_back(h voidptr) string {
	buf := [256]u16{}
	n := C.GetWindowTextW(h, &buf[0], 256)
	return unsafe { string_from_wide2(&buf[0], n) }
}

fn main() {
	child := ws_child | ws_visible
	win := make(ws_overlappedwindow | ws_visible, 'STATIC', 'Insert values', 100, 100, 360, 180, unsafe { nil })
	make(child, 'STATIC', 'Insert a string', 10, 14, 110, 22, win)
	entry := make(child | ws_border | es_autohscroll, 'EDIT', '', 130, 10, 200, 24, win)
	make(child, 'STATIC', 'Insert 75000', 10, 50, 110, 22, win)
	spin := make(child | ws_border | es_number, 'EDIT', '', 130, 46, 200, 24, win)
	make(child, 'BUTTON', 'Validate', 130, 86, 80, 28, win)
	println('Window created')

	// The program fills the controls itself (no human at the keyboard).
	C.SetWindowTextW(entry, 'Hello, World'.to_wide())
	C.SetWindowTextW(spin, '75000'.to_wide())
	C.ShowWindow(win, 5)

	// Keep the window on screen and serviced for about one second.
	start := C.GetTickCount()
	mut msg := [8]u64{} // large enough for a MSG
	for C.GetTickCount() - start < 1000 {
		for C.PeekMessageW(&msg[0], unsafe { nil }, 0, 0, 1) != 0 {
			C.TranslateMessage(&msg[0])
			C.DispatchMessageW(&msg[0])
		}
		C.MsgWaitForMultipleObjects(0, unsafe { nil }, 0, 20, 0x04FF)
	}

	// Read the controls back.
	println('String entered: ${read_back(entry)}')
	println('Integer entered: ${read_back(spin).int()}')

	C.DestroyWindow(win)
	println('Window closed')
}
