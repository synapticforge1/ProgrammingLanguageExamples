// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through V C interop; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <windows.h>
#flag windows -luser32

fn C.CreateWindowExW(u32, &u16, &u16, u32, int, int, int, int, voidptr, voidptr, voidptr, voidptr) voidptr
fn C.CreateMenu() voidptr
fn C.CreatePopupMenu() voidptr
fn C.AppendMenuW(voidptr, u32, u64, &u16) int
fn C.SetMenu(voidptr, voidptr) int
fn C.GetMenuItemCount(voidptr) int
fn C.GetMenuStringW(voidptr, u32, &u16, int, u32) int
fn C.ShowWindow(voidptr, int) int
fn C.PostMessageW(voidptr, u32, u64, i64) int
fn C.PeekMessageW(voidptr, voidptr, u32, u32, u32) int
fn C.DestroyWindow(voidptr) int
fn C.IsWindow(voidptr) int
fn C.Sleep(u32)

struct Msg {
mut:
	hwnd    voidptr
	message u32
	wparam  u64
	lparam  i64
	time    u32
	x       int
	y       int
}

fn menu_string(popup voidptr, id u32) string {
	buf := [64]u16{}
	n := C.GetMenuStringW(popup, id, &buf[0], 64, 0)
	return unsafe { string_from_wide2(&buf[0], n) }
}

fn main() {
	labels := ['1: fee fie', '2: huff and puff', '3: mirror mirror', '4: tick tock', '5: Exit']
	hwnd := C.CreateWindowExW(0, 'STATIC'.to_wide(), 'M E N U'.to_wide(), 0x10CF0000, 100, 100, 500, 450, unsafe { nil },
		unsafe { nil }, unsafe { nil }, unsafe { nil })
	bar := C.CreateMenu()
	popup := C.CreatePopupMenu()
	for i, l in labels {
		C.AppendMenuW(popup, 0, u64(i + 1), l.to_wide())
	}
	C.AppendMenuW(bar, 0x10, u64(popup), 'M E N U'.to_wide())
	C.SetMenu(hwnd, bar)
	C.ShowWindow(hwnd, 5)
	println('Window created: M E N U')

	println('Menu items: ${C.GetMenuItemCount(popup)}')
	for i in 1 .. 6 {
		println(menu_string(popup, u32(i)))
	}

	// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
	C.PostMessageW(hwnd, 0x0111, 3, 0)
	mut msg := Msg{}
	for {
		if C.PeekMessageW(&msg, unsafe { nil }, 0, 0, 1) != 0 && msg.message == 0x0111 {
			break
		}
	}
	text := menu_string(popup, u32(msg.wparam))
	println('Menu item invoked: ${msg.wparam}')
	println('You chose : ${text[3..]}')

	C.Sleep(1000)
	C.DestroyWindow(hwnd)
	if C.IsWindow(hwnd) != 0 {
		println('Window open')
	} else {
		println('Window closed')
	}
}
