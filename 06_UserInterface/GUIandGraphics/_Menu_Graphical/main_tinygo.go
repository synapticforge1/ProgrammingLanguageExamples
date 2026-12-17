// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through cgo (TinyGo has no syscall.NewLazyDLL and its MinGW has no user32 import library, so user32 is loaded with LoadLibrary/GetProcAddress); the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

/*
typedef unsigned short WCHAR;
typedef struct { void *hwnd; unsigned message; unsigned long long wParam; long long lParam; unsigned time; int x, y; } MSG;
__declspec(dllimport) void *__stdcall LoadLibraryA(const char*);
__declspec(dllimport) void *__stdcall GetProcAddress(void*, const char*);
__declspec(dllimport) void __stdcall Sleep(unsigned);
#define DEF(R, N, P, A) static R N P { typedef R (__stdcall *F) P; static F f; if (!f) f = (F)GetProcAddress(LoadLibraryA("user32.dll"), #N); return f A; }
DEF(void*, CreateWindowExW, (unsigned a, const WCHAR *b, const WCHAR *c, unsigned d, int e, int f_, int g, int h, void *i, void *j, void *k, void *l), (a, b, c, d, e, f_, g, h, i, j, k, l))
DEF(void*, CreateMenu, (void), ())
DEF(void*, CreatePopupMenu, (void), ())
DEF(int, AppendMenuW, (void *a, unsigned b, unsigned long long c, const WCHAR *d), (a, b, c, d))
DEF(int, SetMenu, (void *a, void *b), (a, b))
DEF(int, GetMenuItemCount, (void *a), (a))
DEF(int, GetMenuStringW, (void *a, unsigned b, WCHAR *c, int d, unsigned e), (a, b, c, d, e))
DEF(int, ShowWindow, (void *a, int b), (a, b))
DEF(int, PostMessageW, (void *a, unsigned b, unsigned long long c, long long d), (a, b, c, d))
DEF(int, PeekMessageW, (MSG *a, void *b, unsigned c, unsigned d, unsigned e), (a, b, c, d, e))
DEF(int, DestroyWindow, (void *a), (a))
DEF(int, IsWindow, (void *a), (a))
#define WS_SHOWN 0x10CF0000
*/
import "C"

import (
	"fmt"
	"unsafe"
)

func w(s string) *C.WCHAR {
	u := make([]C.WCHAR, 0, len(s)+1)
	for _, r := range s {
		u = append(u, C.WCHAR(r))
	}
	u = append(u, 0)
	return &u[0]
}

func menuString(popup unsafe.Pointer, id C.uint) string {
	var buf [64]C.WCHAR
	n := C.GetMenuStringW(popup, id, &buf[0], 64, 0)
	r := make([]rune, n)
	for i := range r {
		r[i] = rune(buf[i])
	}
	return string(r)
}

func main() {
	labels := []string{"1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit"}
	hwnd := C.CreateWindowExW(0, w("STATIC"), w("M E N U"), C.WS_SHOWN, 100, 100, 500, 450, nil, nil, nil, nil)
	bar := C.CreateMenu()
	popup := C.CreatePopupMenu()
	for i, l := range labels {
		C.AppendMenuW(popup, 0, C.ulonglong(i+1), w(l))
	}
	C.AppendMenuW(bar, 0x10, C.ulonglong(uintptr(popup)), w("M E N U"))
	C.SetMenu(hwnd, bar)
	C.ShowWindow(hwnd, 5)
	fmt.Println("Window created: M E N U")

	fmt.Printf("Menu items: %d\n", int(C.GetMenuItemCount(popup)))
	for i := 1; i <= 5; i++ {
		fmt.Println(menuString(popup, C.uint(i)))
	}

	// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
	C.PostMessageW(hwnd, 0x0111, 3, 0)
	var m C.MSG
	for {
		if C.PeekMessageW(&m, nil, 0, 0, 1) != 0 && m.message == 0x0111 {
			break
		}
	}
	text := menuString(popup, C.uint(m.wParam))
	fmt.Printf("Menu item invoked: %d\n", int(m.wParam))
	fmt.Printf("You chose : %s\n", text[3:])

	C.Sleep(1000)
	C.DestroyWindow(hwnd)
	if C.IsWindow(hwnd) != 0 {
		fmt.Println("Window open")
	} else {
		fmt.Println("Window closed")
	}
}
