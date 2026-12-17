// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through foreign imports; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

foreign import user32 "system:user32.lib"
foreign import kernel32 "system:kernel32.lib"

@(default_calling_convention = "system")
foreign user32 {
	CreateWindowExW :: proc(ex: u32, cls: [^]u16, name: [^]u16, style: u32, x, y, w, h: i32, parent, menu, inst, param: rawptr) -> rawptr ---
	CreateMenu :: proc() -> rawptr ---
	CreatePopupMenu :: proc() -> rawptr ---
	AppendMenuW :: proc(menu: rawptr, flags: u32, id: uintptr, text: [^]u16) -> i32 ---
	SetMenu :: proc(hwnd: rawptr, menu: rawptr) -> i32 ---
	GetMenuItemCount :: proc(menu: rawptr) -> i32 ---
	GetMenuStringW :: proc(menu: rawptr, id: u32, text: [^]u16, max: i32, flags: u32) -> i32 ---
	ShowWindow :: proc(hwnd: rawptr, cmd: i32) -> i32 ---
	PostMessageW :: proc(hwnd: rawptr, msg: u32, w: uintptr, l: int) -> i32 ---
	PeekMessageW :: proc(msg: ^MSG, hwnd: rawptr, min, max, remove: u32) -> i32 ---
	DestroyWindow :: proc(hwnd: rawptr) -> i32 ---
	IsWindow :: proc(hwnd: rawptr) -> i32 ---
}

@(default_calling_convention = "system")
foreign kernel32 {
	Sleep :: proc(ms: u32) ---
}

MSG :: struct {
	hwnd:    rawptr,
	message: u32,
	wParam:  uintptr,
	lParam:  int,
	time:    u32,
	x, y:    i32,
}

wide :: proc(s: string) -> [^]u16 {
	w := make([]u16, len(s) + 1)
	for c, i in transmute([]u8)s {
		w[i] = u16(c)
	}
	return raw_data(w)
}

menu_string :: proc(popup: rawptr, id: u32) -> string {
	buf: [64]u16
	n := GetMenuStringW(popup, id, raw_data(buf[:]), 64, 0)
	b: [64]u8
	for i in 0 ..< int(n) {
		b[i] = u8(buf[i])
	}
	return strings.clone(string(b[:n]))
}

main :: proc() {
	labels := [?]string{"1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit"}
	hwnd := CreateWindowExW(0, wide("STATIC"), wide("M E N U"), 0x10CF0000, 100, 100, 500, 450, nil, nil, nil, nil)
	bar := CreateMenu()
	popup := CreatePopupMenu()
	for l, i in labels {
		AppendMenuW(popup, 0, uintptr(i + 1), wide(l))
	}
	AppendMenuW(bar, 0x10, uintptr(popup), wide("M E N U"))
	SetMenu(hwnd, bar)
	ShowWindow(hwnd, 5)
	fmt.println("Window created: M E N U")

	fmt.println("Menu items:", GetMenuItemCount(popup))
	for i in 1 ..= 5 {
		fmt.println(menu_string(popup, u32(i)))
	}

	// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
	PostMessageW(hwnd, 0x0111, 3, 0)
	msg: MSG
	for {
		if PeekMessageW(&msg, nil, 0, 0, 1) != 0 && msg.message == 0x0111 {
			break
		}
	}
	text := menu_string(popup, u32(msg.wParam))
	fmt.println("Menu item invoked:", msg.wParam)
	fmt.println("You chose :", text[3:])

	Sleep(1000)
	DestroyWindow(hwnd)
	fmt.println(IsWindow(hwnd) != 0 ? "Window open" : "Window closed")
}
