// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through syscall.NewLazyDLL; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"runtime"
	"syscall"
	"unsafe"
)

var (
	user32   = syscall.NewLazyDLL("user32.dll")
	kernel32 = syscall.NewLazyDLL("kernel32.dll")

	createWindowEx   = user32.NewProc("CreateWindowExW")
	createMenu       = user32.NewProc("CreateMenu")
	createPopupMenu  = user32.NewProc("CreatePopupMenu")
	appendMenu       = user32.NewProc("AppendMenuW")
	setMenu          = user32.NewProc("SetMenu")
	getMenuItemCount = user32.NewProc("GetMenuItemCount")
	getMenuString    = user32.NewProc("GetMenuStringW")
	showWindow       = user32.NewProc("ShowWindow")
	postMessage      = user32.NewProc("PostMessageW")
	peekMessage      = user32.NewProc("PeekMessageW")
	destroyWindow    = user32.NewProc("DestroyWindow")
	isWindow         = user32.NewProc("IsWindow")
	sleep            = kernel32.NewProc("Sleep")
)

type msg struct {
	hwnd    uintptr
	message uint32
	wParam  uintptr
	lParam  uintptr
	time    uint32
	x, y    int32
}

func w(s string) *uint16 { p, _ := syscall.UTF16PtrFromString(s); return p }

func menuString(popup uintptr, id uintptr) string {
	var buf [64]uint16
	n, _, _ := getMenuString.Call(popup, id, uintptr(unsafe.Pointer(&buf[0])), 64, 0)
	return syscall.UTF16ToString(buf[:n])
}

func main() {
	labels := []string{"1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit"}
	hwnd, _, _ := createWindowEx.Call(0, uintptr(unsafe.Pointer(w("STATIC"))), uintptr(unsafe.Pointer(w("M E N U"))),
		0x10CF0000, 100, 100, 500, 450, 0, 0, 0, 0)
	bar, _, _ := createMenu.Call()
	popup, _, _ := createPopupMenu.Call()
	for i, l := range labels {
		appendMenu.Call(popup, 0, uintptr(i+1), uintptr(unsafe.Pointer(w(l))))
	}
	appendMenu.Call(bar, 0x10, popup, uintptr(unsafe.Pointer(w("M E N U"))))
	setMenu.Call(hwnd, bar)
	showWindow.Call(hwnd, 5)
	fmt.Println("Window created: M E N U")

	n, _, _ := getMenuItemCount.Call(popup)
	fmt.Printf("Menu items: %d\n", int32(n))
	for i := 1; i <= 5; i++ {
		fmt.Println(menuString(popup, uintptr(i)))
	}

	// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
	postMessage.Call(hwnd, 0x0111, 3, 0)
	var m msg
	for {
		r, _, _ := peekMessage.Call(uintptr(unsafe.Pointer(&m)), 0, 0, 0, 1)
		if r != 0 && m.message == 0x0111 {
			break
		}
	}
	text := menuString(popup, m.wParam)
	fmt.Printf("Menu item invoked: %d\n", m.wParam)
	fmt.Printf("You chose : %s\n", text[3:])

	sleep.Call(1000)
	destroyWindow.Call(hwnd)
	if r, _, _ := isWindow.Call(hwnd); r != 0 {
		fmt.Println("Window open")
	} else {
		fmt.Println("Window closed")
	}
}

// A Win32 window belongs to the OS thread that created it; keep main on one thread.
func init() { runtime.LockOSThread() }
