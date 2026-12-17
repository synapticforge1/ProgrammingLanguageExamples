// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_go.go (Rosetta Code has no TinyGo solution). TinyGo cannot load DLLs from Go (syscall.LoadLibrary is not implemented) and ships no user32 import library, so a cgo helper loads user32.dll with LoadLibraryW and calls the Win32 API through it (D67). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

/*
#include <windows.h>

typedef HWND (WINAPI *CreateWindowExW_t)(DWORD, LPCWSTR, LPCWSTR, DWORD, int, int, int, int, HWND, HMENU, HINSTANCE, LPVOID);
typedef int (WINAPI *GetWindowTextW_t)(HWND, LPWSTR, int);
typedef BOOL (WINAPI *PeekMessageW_t)(LPMSG, HWND, UINT, UINT, UINT);
typedef BOOL (WINAPI *TranslateMessage_t)(const MSG *);
typedef LRESULT (WINAPI *DispatchMessageW_t)(const MSG *);
typedef LRESULT (WINAPI *SendMessageW_t)(HWND, UINT, WPARAM, LPARAM);
typedef BOOL (WINAPI *IsWindow_t)(HWND);

static HMODULE u32;
#define FN(name) ((name##_t)GetProcAddress(u32, #name))

static HWND make_window(void) {
	u32 = LoadLibraryW(L"user32.dll");
	// STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
	return FN(CreateWindowExW)(0, L"STATIC", L"Hello", WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100, 400, 300, NULL, NULL, GetModuleHandleW(NULL), NULL);
}
static int window_title(HWND w, wchar_t *buf, int n) { return FN(GetWindowTextW)(w, buf, n); }
static void pump_for_a_second(void) {
	ULONGLONG end = GetTickCount64() + 1000;
	MSG msg;
	while (GetTickCount64() < end) {
		while (FN(PeekMessageW)(&msg, NULL, 0, 0, PM_REMOVE)) { FN(TranslateMessage)(&msg); FN(DispatchMessageW)(&msg); }
		Sleep(10);
	}
}
static int close_window(HWND w) { FN(SendMessageW)(w, WM_CLOSE, 0, 0); return FN(IsWindow)(w); }
*/
import "C"

import "fmt"

func main() {
	win := C.make_window()
	if win == nil {
		fmt.Println("Window not created")
		return
	}
	var buf [64]C.wchar_t
	n := int(C.window_title(win, &buf[0], 64))
	title := make([]rune, n)
	for i := 0; i < n; i++ {
		title[i] = rune(buf[i])
	}
	fmt.Println("Window created:", string(title))

	C.pump_for_a_second() // keep the window open for about a second, handling its messages

	if C.close_window(win) != 0 { // WM_CLOSE: the request to close
		fmt.Println("Window still open")
	} else {
		fmt.Println("Window closed")
	}
}
