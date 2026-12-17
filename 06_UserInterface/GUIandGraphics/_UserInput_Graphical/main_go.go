// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for Windows (D67: Win32 controls through the syscall package instead of gotk3/GTK). See ATTRIBUTION.md.
// The RC layout (a label, a string field, a number field and an accept button) and its validation (a non-empty
// string and the number 75000) are kept. The program fills the fields itself, reads them back, prints what it read
// and closes the window after about one second.
package main

import (
	"fmt"
	"runtime"
	"strconv"
	"syscall"
	"time"
	"unsafe"
)

var (
	user32     = syscall.NewLazyDLL("user32.dll")
	pCreate    = user32.NewProc("CreateWindowExW")
	pSetText   = user32.NewProc("SetWindowTextW")
	pGetText   = user32.NewProc("GetWindowTextW")
	pShow      = user32.NewProc("ShowWindow")
	pDestroy   = user32.NewProc("DestroyWindow")
	pPeek      = user32.NewProc("PeekMessageW")
	pTranslate = user32.NewProc("TranslateMessage")
	pDispatch  = user32.NewProc("DispatchMessageW")
	pMsgWait   = user32.NewProc("MsgWaitForMultipleObjects")
)

const (
	wsChild         = 0x40000000
	wsVisible       = 0x10000000
	wsBorder        = 0x00800000
	wsOverlappedWin = 0x00CF0000
	esAutoHScroll   = 0x80
	esNumber        = 0x2000
)

type msg struct {
	hwnd    uintptr
	message uint32
	wParam  uintptr
	lParam  uintptr
	time    uint32
	ptX     int32
	ptY     int32
	private uint32
}

func u16(s string) *uint16 { p, _ := syscall.UTF16PtrFromString(s); return p }

func make_(style uintptr, cls, text string, x, y, w, h int, parent uintptr) uintptr {
	r, _, _ := pCreate.Call(0, uintptr(unsafe.Pointer(u16(cls))), uintptr(unsafe.Pointer(u16(text))), style,
		uintptr(x), uintptr(y), uintptr(w), uintptr(h), parent, 0, 0, 0)
	return r
}

func setText(h uintptr, s string) { pSetText.Call(h, uintptr(unsafe.Pointer(u16(s)))) }

func getText(h uintptr) string {
	buf := make([]uint16, 256)
	n, _, _ := pGetText.Call(h, uintptr(unsafe.Pointer(&buf[0])), 256)
	return syscall.UTF16ToString(buf[:n])
}

// validateInput is the RC check: a non-empty string and the number 75000.
func validateInput(str1, str2 string) bool {
	n, err := strconv.ParseFloat(str2, 64)
	return len(str1) != 0 && err == nil && n == 75000
}

func main() {
	window := make_(wsOverlappedWin|wsVisible, "STATIC", "Insert values", 100, 100, 360, 200, 0)
	make_(wsChild|wsVisible, "STATIC", "Enter a string and the number 75000", 10, 8, 330, 22, window)
	make_(wsChild|wsVisible, "STATIC", "String:", 10, 40, 60, 22, window)
	se := make_(wsChild|wsVisible|wsBorder|esAutoHScroll, "EDIT", "", 80, 36, 250, 24, window)
	make_(wsChild|wsVisible, "STATIC", "Number:", 10, 76, 60, 22, window)
	ne := make_(wsChild|wsVisible|wsBorder|esNumber, "EDIT", "", 80, 72, 250, 24, window)
	make_(wsChild|wsVisible, "BUTTON", "Accept", 80, 110, 80, 28, window)
	fmt.Println("Window created")

	// The program fills the controls itself (no human at the keyboard).
	setText(se, "Hello, World")
	setText(ne, "75000")
	pShow.Call(window, 5)

	// Keep the window on screen and serviced for about one second.
	end := time.Now().Add(time.Second)
	for time.Now().Before(end) {
		var m msg
		for {
			r, _, _ := pPeek.Call(uintptr(unsafe.Pointer(&m)), 0, 0, 0, 1)
			if r == 0 {
				break
			}
			pTranslate.Call(uintptr(unsafe.Pointer(&m)))
			pDispatch.Call(uintptr(unsafe.Pointer(&m)))
		}
		pMsgWait.Call(0, 0, 0, 20, 0x04FF)
	}

	// Read the controls back.
	str1, str2 := getText(se), getText(ne)
	n, _ := strconv.Atoi(str2)
	fmt.Println("String entered:", str1)
	fmt.Println("Integer entered:", n)
	if !validateInput(str1, str2) {
		fmt.Println("Invalid input")
	}

	pDestroy.Call(window)
	fmt.Println("Window closed")
}

// Win32 windows belong to the thread that created them, so the main goroutine stays on one OS thread.
func init() { runtime.LockOSThread() }
