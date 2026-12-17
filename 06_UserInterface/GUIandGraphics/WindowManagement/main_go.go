// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (the Rosetta Code Go solution needs GTK3 through cgo, which is not available here). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through the syscall package, on the predefined STATIC window class (no callback, so TinyGo builds it too); D67: the window closes itself after a second.
package main

import (
	"fmt"
	"runtime"
	"syscall"
	"time"
	"unsafe"
)

var (
	user32   = syscall.NewLazyDLL("user32.dll")
	kernel32 = syscall.NewLazyDLL("kernel32.dll")

	pGetModuleHandle  = kernel32.NewProc("GetModuleHandleW")
	pCreateWindowEx   = user32.NewProc("CreateWindowExW")
	pDestroyWindow    = user32.NewProc("DestroyWindow")
	pShowWindow       = user32.NewProc("ShowWindow")
	pUpdateWindow     = user32.NewProc("UpdateWindow")
	pMoveWindow       = user32.NewProc("MoveWindow")
	pGetWindowRect    = user32.NewProc("GetWindowRect")
	pIsWindowVisible  = user32.NewProc("IsWindowVisible")
	pIsIconic         = user32.NewProc("IsIconic")
	pIsZoomed         = user32.NewProc("IsZoomed")
	pIsWindow         = user32.NewProc("IsWindow")
	pPeekMessage      = user32.NewProc("PeekMessageW")
	pTranslateMessage = user32.NewProc("TranslateMessage")
	pDispatchMessage  = user32.NewProc("DispatchMessageW")
)

const (
	wsOverlappedWindow = 0x00CF0000
	swHide             = 0
	swMaximize         = 3
	swShow             = 5
	swMinimize         = 6
	swRestore          = 9
)

type rect struct{ left, top, right, bottom int32 }

type msg struct {
	hwnd    uintptr
	message uint32
	wParam  uintptr
	lParam  uintptr
	time    uint32
	ptX     int32
	ptY     int32
}

func pump() {
	var m msg
	for {
		r, _, _ := pPeekMessage.Call(uintptr(unsafe.Pointer(&m)), 0, 0, 0, 1)
		if r == 0 {
			return
		}
		pTranslateMessage.Call(uintptr(unsafe.Pointer(&m)))
		pDispatchMessage.Call(uintptr(unsafe.Pointer(&m)))
	}
}

func flag(proc *syscall.LazyProc, hwnd uintptr) string {
	r, _, _ := proc.Call(hwnd)
	if r != 0 {
		return "true"
	}
	return "false"
}

func main() {
	hInstance, _, _ := pGetModuleHandle.Call(0)
	// A predefined window class needs no window procedure (TinyGo has no syscall.NewCallback).
	className, _ := syscall.UTF16PtrFromString("STATIC")
	title, _ := syscall.UTF16PtrFromString("Universal Window Manager")

	hwnd, _, _ := pCreateWindowEx.Call(0, uintptr(unsafe.Pointer(className)), uintptr(unsafe.Pointer(title)),
		wsOverlappedWindow, 0, 0, 400, 300, 0, 0, hInstance, 0)
	if hwnd == 0 {
		fmt.Println("Window creation failed")
		return
	}
	pShowWindow.Call(hwnd, swShow)
	pUpdateWindow.Call(hwnd)
	pump()
	fmt.Println("Window created: Universal Window Manager")

	pShowWindow.Call(hwnd, swHide)
	fmt.Printf("Window hidden: visible=%s\n", flag(pIsWindowVisible, hwnd))

	pShowWindow.Call(hwnd, swShow)
	fmt.Printf("Window shown: visible=%s\n", flag(pIsWindowVisible, hwnd))

	pShowWindow.Call(hwnd, swMinimize)
	fmt.Printf("Window minimized: minimized=%s\n", flag(pIsIconic, hwnd))

	pShowWindow.Call(hwnd, swRestore)
	fmt.Printf("Window restored: minimized=%s maximized=%s\n", flag(pIsIconic, hwnd), flag(pIsZoomed, hwnd))

	pShowWindow.Call(hwnd, swMaximize)
	fmt.Printf("Window maximized: maximized=%s\n", flag(pIsZoomed, hwnd))

	pShowWindow.Call(hwnd, swRestore)
	fmt.Printf("Window restored: minimized=%s maximized=%s\n", flag(pIsIconic, hwnd), flag(pIsZoomed, hwnd))

	var r rect
	pMoveWindow.Call(hwnd, 100, 80, 400, 300, 1)
	pGetWindowRect.Call(hwnd, uintptr(unsafe.Pointer(&r)))
	fmt.Printf("Window moved: x=%d y=%d\n", r.left, r.top)

	pMoveWindow.Call(hwnd, 100, 80, 640, 480, 1)
	pGetWindowRect.Call(hwnd, uintptr(unsafe.Pointer(&r)))
	fmt.Printf("Window resized: width=%d height=%d\n", r.right-r.left, r.bottom-r.top)

	pump()
	time.Sleep(time.Second)

	pDestroyWindow.Call(hwnd)
	pump()
	fmt.Printf("Window closed: exists=%s\n", flag(pIsWindow, hwnd))
}

// A Win32 window belongs to the OS thread that created it; keep main on one thread.
func init() { runtime.LockOSThread() }
