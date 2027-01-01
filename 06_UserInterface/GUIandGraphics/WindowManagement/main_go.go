// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
package main

/*
#cgo LDFLAGS: -lwebview
typedef void (*callback)(const char *id, const char *arguments, void *window);
void *webview_create(int debug, void *parent);
int webview_destroy(void *window);
int webview_run(void *window);
int webview_terminate(void *window);
int webview_set_title(void *window, const char *title);
int webview_set_size(void *window, int width, int height, int hint);
int webview_bind(void *window, const char *name, callback function, void *argument);
int webview_init(void *window, const char *script);
int webview_set_html(void *window, const char *html);
void *webview_get_window(void *window);
int webview_eval(void *window, const char *script);
// These functions are in window.cc, which verify.ts builds into the library.
int window_visible(void *handle);
int window_minimized(void *handle);
int window_maximized(void *handle);
int window_x(void *handle);
int window_y(void *handle);
int window_width(void *handle);
int window_height(void *handle);
int window_exists(void *handle);
void window_hide(void *handle);
void window_show(void *handle);
void window_minimize(void *handle);
void window_maximize(void *handle);
void window_restore(void *handle);
void window_move(void *handle, int x, int y);
void window_resize(void *handle, int width, int height);
// the Go functions below
void runSteps(char *id, char *arguments, void *window);
void maximize(char *id, char *arguments, void *window);
void minimize(char *id, char *arguments, void *window);
void terminate(char *id, char *arguments, void *window);
*/
import "C"

import (
	"fmt"
	"os"
	"runtime"
	"unsafe"
)

// Does each thing once and prints what the system then reports.
//
//export runSteps
func runSteps(id, arguments *C.char, window unsafe.Pointer) {
	handle := C.webview_get_window(window)
	C.window_hide(handle)
	fmt.Printf("Window hidden: visible=%t\n", C.window_visible(handle) != 0)
	C.window_show(handle)
	fmt.Printf("Window shown: visible=%t\n", C.window_visible(handle) != 0)
	C.window_minimize(handle)
	fmt.Printf("Window minimized: minimized=%t\n", C.window_minimized(handle) != 0)
	C.window_restore(handle)
	fmt.Printf("Window restored: minimized=%t maximized=%t\n", C.window_minimized(handle) != 0, C.window_maximized(handle) != 0)
	C.window_maximize(handle)
	fmt.Printf("Window maximized: maximized=%t\n", C.window_maximized(handle) != 0)
	C.window_restore(handle)
	fmt.Printf("Window restored: minimized=%t maximized=%t\n", C.window_minimized(handle) != 0, C.window_maximized(handle) != 0)
	C.window_move(handle, 100, 80)
	fmt.Printf("Window moved: x=%d y=%d\n", C.window_x(handle), C.window_y(handle))
	C.window_resize(handle, 640, 480)
	fmt.Printf("Window resized: width=%d height=%d\n", C.window_width(handle), C.window_height(handle))
	C.webview_eval(window, C.CString("setTimeout(uiTerminate, 1000)"))
}

// The three buttons of the page.
//
//export maximize
func maximize(id, arguments *C.char, window unsafe.Pointer) {
	handle := C.webview_get_window(window)
	if C.window_maximized(handle) != 0 {
		C.window_restore(handle)
	} else {
		C.window_maximize(handle)
	}
}

//export minimize
func minimize(id, arguments *C.char, window unsafe.Pointer) {
	C.window_minimize(C.webview_get_window(window))
}

//export terminate
func terminate(id, arguments *C.char, window unsafe.Pointer) {
	C.webview_terminate(window)
}

// Keep main on the program's first thread: windows belong to one thread, on a Mac to the first.
func init() { runtime.LockOSThread() }

func main() {
	html, err := os.ReadFile("rsc/index.html")
	if err != nil {
		fmt.Println(err)
		os.Exit(1)
	}
	window := C.webview_create(0, nil)
	if window == nil {
		fmt.Println("Window not created")
		os.Exit(1)
	}
	C.webview_set_title(window, C.CString("Universal Window Manager"))
	C.webview_set_size(window, 800, 600, 0)
	C.webview_bind(window, C.CString("runSteps"), C.callback(C.runSteps), window)
	C.webview_bind(window, C.CString("uiMaximize"), C.callback(C.maximize), window)
	C.webview_bind(window, C.CString("uiMinimize"), C.callback(C.minimize), window)
	C.webview_bind(window, C.CString("uiTerminate"), C.callback(C.terminate), window)
	C.webview_init(window, C.CString("window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));"))
	C.webview_set_html(window, C.CString(string(html)))
	fmt.Println("Window created: Universal Window Manager")
	handle := C.webview_get_window(window)
	C.webview_run(window) // until terminate ends it
	C.webview_destroy(window)
	fmt.Printf("Window closed: exists=%t\n", C.window_exists(handle) != 0)
}
