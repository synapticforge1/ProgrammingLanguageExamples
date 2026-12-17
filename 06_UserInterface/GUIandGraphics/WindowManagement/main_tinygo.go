// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_go.go (TinyGo has no syscall.LoadLibrary, so Win32 is reached through cgo). Task text: GFDL 1.3. See ATTRIBUTION.md.
// user32.dll is loaded at run time (the TinyGo linker is not given -luser32); D67: the window closes itself after a second.
package main

/*
#include <windows.h>

static FARPROC api(const char *name) {
	return GetProcAddress(LoadLibraryA("user32.dll"), name);
}
static HWND create(const char *title) {
	return ((HWND(WINAPI *)(DWORD, LPCSTR, LPCSTR, DWORD, int, int, int, int, HWND, HMENU, HINSTANCE, LPVOID))api("CreateWindowExA"))(0, "STATIC", title, WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, NULL, NULL, NULL, NULL);
}
static int show(HWND h, int c) { return ((BOOL(WINAPI *)(HWND, int))api("ShowWindow"))(h, c); }
static int update(HWND h) { return ((BOOL(WINAPI *)(HWND))api("UpdateWindow"))(h); }
static int move(HWND h, int x, int y, int w, int ht) { return ((BOOL(WINAPI *)(HWND, int, int, int, int, BOOL))api("MoveWindow"))(h, x, y, w, ht, TRUE); }
static int rect(HWND h, long *out) {
	RECT r;
	int ok = ((BOOL(WINAPI *)(HWND, LPRECT))api("GetWindowRect"))(h, &r);
	out[0] = r.left; out[1] = r.top; out[2] = r.right; out[3] = r.bottom;
	return ok;
}
static int visible(HWND h) { return ((BOOL(WINAPI *)(HWND))api("IsWindowVisible"))(h); }
static int iconic(HWND h) { return ((BOOL(WINAPI *)(HWND))api("IsIconic"))(h); }
static int zoomed(HWND h) { return ((BOOL(WINAPI *)(HWND))api("IsZoomed"))(h); }
static int exists(HWND h) { return ((BOOL(WINAPI *)(HWND))api("IsWindow"))(h); }
static int destroy(HWND h) { return ((BOOL(WINAPI *)(HWND))api("DestroyWindow"))(h); }
static void pump(void) {
	MSG m;
	BOOL (WINAPI *peek)(LPMSG, HWND, UINT, UINT, UINT) = (void *)api("PeekMessageA");
	BOOL (WINAPI *tr)(const MSG *) = (void *)api("TranslateMessage");
	LRESULT (WINAPI *disp)(const MSG *) = (void *)api("DispatchMessageA");
	while (peek(&m, NULL, 0, 0, PM_REMOVE)) { tr(&m); disp(&m); }
}
static void pause(void) { Sleep(1000); }
*/
import "C"

import (
	"fmt"
	"unsafe"
)

const (
	swHide     = 0
	swMaximize = 3
	swShow     = 5
	swMinimize = 6
	swRestore  = 9
)

func tf(n C.int) string {
	if n != 0 {
		return "true"
	}
	return "false"
}

func main() {
	title := C.CString("Universal Window Manager")
	defer C.free(unsafe.Pointer(title))
	hwnd := C.create(title)
	if hwnd == nil {
		fmt.Println("Window creation failed")
		return
	}
	C.show(hwnd, swShow)
	C.update(hwnd)
	C.pump()
	fmt.Println("Window created: Universal Window Manager")

	C.show(hwnd, swHide)
	fmt.Printf("Window hidden: visible=%s\n", tf(C.visible(hwnd)))

	C.show(hwnd, swShow)
	fmt.Printf("Window shown: visible=%s\n", tf(C.visible(hwnd)))

	C.show(hwnd, swMinimize)
	fmt.Printf("Window minimized: minimized=%s\n", tf(C.iconic(hwnd)))

	C.show(hwnd, swRestore)
	fmt.Printf("Window restored: minimized=%s maximized=%s\n", tf(C.iconic(hwnd)), tf(C.zoomed(hwnd)))

	C.show(hwnd, swMaximize)
	fmt.Printf("Window maximized: maximized=%s\n", tf(C.zoomed(hwnd)))

	C.show(hwnd, swRestore)
	fmt.Printf("Window restored: minimized=%s maximized=%s\n", tf(C.iconic(hwnd)), tf(C.zoomed(hwnd)))

	var r [4]C.long
	C.move(hwnd, 100, 80, 400, 300)
	C.rect(hwnd, &r[0])
	fmt.Printf("Window moved: x=%d y=%d\n", r[0], r[1])

	C.move(hwnd, 100, 80, 640, 480)
	C.rect(hwnd, &r[0])
	fmt.Printf("Window resized: width=%d height=%d\n", r[2]-r[0], r[3]-r[1])

	C.pump()
	C.pause()

	C.destroy(hwnd)
	C.pump()
	fmt.Printf("Window closed: exists=%s\n", tf(C.exists(hwnd)))
}
