// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (the Rosetta Code Go solutions need GTK, SDL or x11 bindings, which this toolchain lacks; D67: a real window through the Win32 API). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"runtime"
	"syscall"
	"time"
	"unsafe"
)

var (
	user32 = syscall.NewLazyDLL("user32.dll")

	createWindowEx = user32.NewProc("CreateWindowExW")
	getWindowText  = user32.NewProc("GetWindowTextW")
	peekMessage    = user32.NewProc("PeekMessageW")
	translateMsg   = user32.NewProc("TranslateMessage")
	dispatchMsg    = user32.NewProc("DispatchMessageW")
	sendMessage    = user32.NewProc("SendMessageW")
	isWindow       = user32.NewProc("IsWindow")
)

type msg struct {
	hwnd    uintptr
	message uint32
	wParam  uintptr
	lParam  uintptr
	time    uint32
	x, y    int32
}

func init() {
	// a window belongs to the thread that created it: keep this goroutine on one OS thread
	runtime.LockOSThread()
}

func main() {
	const wsOverlappedWindow = 0x00CF0000
	const wsVisible = 0x10000000
	// STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
	class, _ := syscall.UTF16PtrFromString("STATIC")
	name, _ := syscall.UTF16PtrFromString("Hello")
	win, _, _ := createWindowEx.Call(0, uintptr(unsafe.Pointer(class)), uintptr(unsafe.Pointer(name)),
		wsOverlappedWindow|wsVisible, 100, 100, 400, 300, 0, 0, 0, 0)
	if win == 0 {
		fmt.Println("Window not created")
		return
	}
	title := make([]uint16, 64)
	n, _, _ := getWindowText.Call(win, uintptr(unsafe.Pointer(&title[0])), 64)
	fmt.Println("Window created:", syscall.UTF16ToString(title[:n]))

	// keep the window open for about a second, handling its messages
	end := time.Now().Add(time.Second)
	var m msg
	for time.Now().Before(end) {
		for {
			r, _, _ := peekMessage.Call(uintptr(unsafe.Pointer(&m)), 0, 0, 0, 1)
			if r == 0 {
				break
			}
			translateMsg.Call(uintptr(unsafe.Pointer(&m)))
			dispatchMsg.Call(uintptr(unsafe.Pointer(&m)))
		}
		time.Sleep(10 * time.Millisecond)
	}

	sendMessage.Call(win, 0x0010, 0, 0) // WM_CLOSE: the request to close
	if r, _, _ := isWindow.Call(win); r != 0 {
		fmt.Println("Window still open")
	} else {
		fmt.Println("Window closed")
	}
}
