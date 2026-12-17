// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for TinyGo (D67: Win32 controls through cgo and LoadLibraryA, because TinyGo has no syscall.LoadLibrary and no user32 import library; main_go.go uses syscall.NewLazyDLL). See ATTRIBUTION.md.
// The RC layout (a label, a string field, a number field and an accept button) and its validation (a non-empty
// string and the number 75000) are kept. The program fills the fields itself, reads them back, prints what it read
// and closes the window after about one second.
package main

/*
// windows.h is not parsed by cgo and TinyGo ships no user32 import library, so user32.dll is loaded with
// LoadLibraryA and its few functions are declared here by hand.
typedef void *HWND;
typedef unsigned int DWORD;
typedef unsigned short WCHAR;
extern void *LoadLibraryA(const char *);
extern void *GetProcAddress(void *, const char *);
extern unsigned long long GetTickCount64(void);

static void *fn(const char *name) {
	static void *user32;
	if (!user32) user32 = LoadLibraryA("user32.dll");
	return GetProcAddress(user32, name);
}

static HWND make(DWORD style, const WCHAR *cls, const WCHAR *text, int x, int y, int w, int h, HWND parent) {
	return ((HWND (*)(DWORD, const WCHAR *, const WCHAR *, DWORD, int, int, int, int, HWND, void *, void *, void *))
		fn("CreateWindowExW"))(0, cls, text, style, x, y, w, h, parent, 0, 0, 0);
}

static void settext(HWND h, const WCHAR *s) { ((int (*)(HWND, const WCHAR *))fn("SetWindowTextW"))(h, s); }
static int gettext(HWND h, WCHAR *buf, int n) { return ((int (*)(HWND, WCHAR *, int))fn("GetWindowTextW"))(h, buf, n); }
static void show(HWND h) { ((int (*)(HWND, int))fn("ShowWindow"))(h, 5); }
static void destroy(HWND h) { ((int (*)(HWND))fn("DestroyWindow"))(h); }

static void pump(int ms) {
	unsigned long long end = GetTickCount64() + ms;
	long long msg[8]; // large enough for a MSG
	int (*peek)(void *, HWND, DWORD, DWORD, DWORD) = fn("PeekMessageW");
	int (*translate)(const void *) = fn("TranslateMessage");
	long long (*dispatch)(const void *) = fn("DispatchMessageW");
	DWORD (*wait)(DWORD, const void *, int, DWORD, DWORD) = fn("MsgWaitForMultipleObjects");
	while (GetTickCount64() < end) {
		while (peek(msg, 0, 0, 0, 1)) { translate(msg); dispatch(msg); }
		wait(0, 0, 0, 20, 0x04FF);
	}
}
*/
import "C"

import (
	"fmt"
	"strconv"
	"unicode/utf16"
	"unsafe"
)

func w16(s string) *C.WCHAR {
	u := utf16.Encode([]rune(s + "\x00"))
	return (*C.WCHAR)(unsafe.Pointer(&u[0]))
}

func make_(style C.DWORD, cls, text string, x, y, w, h int, parent C.HWND) C.HWND {
	return C.make(style, w16(cls), w16(text), C.int(x), C.int(y), C.int(w), C.int(h), parent)
}

func setText(h C.HWND, s string) { C.settext(h, w16(s)) }

func getText(h C.HWND) string {
	buf := make([]uint16, 256)
	n := C.gettext(h, (*C.WCHAR)(unsafe.Pointer(&buf[0])), 256)
	return string(utf16.Decode(buf[:n]))
}

// validateInput is the RC check: a non-empty string and the number 75000.
func validateInput(str1, str2 string) bool {
	n, err := strconv.ParseFloat(str2, 64)
	return len(str1) != 0 && err == nil && n == 75000
}

func main() {
	const child C.DWORD = 0x40000000 | 0x10000000
	window := make_(0x00CF0000|0x10000000, "STATIC", "Insert values", 100, 100, 360, 200, nil)
	make_(child, "STATIC", "Enter a string and the number 75000", 10, 8, 330, 22, window)
	make_(child, "STATIC", "String:", 10, 40, 60, 22, window)
	se := make_(child|0x00800000|0x80, "EDIT", "", 80, 36, 250, 24, window)
	make_(child, "STATIC", "Number:", 10, 76, 60, 22, window)
	ne := make_(child|0x00800000|0x2000, "EDIT", "", 80, 72, 250, 24, window)
	make_(child, "BUTTON", "Accept", 80, 110, 80, 28, window)
	fmt.Println("Window created")

	// The program fills the controls itself (no human at the keyboard).
	setText(se, "Hello, World")
	setText(ne, "75000")
	C.show(window)

	// Keep the window on screen and serviced for about one second.
	C.pump(1000)

	// Read the controls back.
	str1, str2 := getText(se), getText(ne)
	n, _ := strconv.Atoi(str2)
	fmt.Println("String entered:", str1)
	fmt.Println("Integer entered:", n)
	if !validateInput(str1, str2) {
		fmt.Println("Invalid input")
	}

	C.destroy(window)
	fmt.Println("Window closed")
}
