// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
void closeWindow(char *id, char *arguments, void *window); // the Go function below
*/
import "C"

import (
	"fmt"
	"os"
	"runtime"
	"unsafe"
)

// The page's arguments arrive as a JSON list, here ["..."].
//
//export closeWindow
func closeWindow(id, arguments *C.char, window unsafe.Pointer) {
	text := C.GoString(arguments)
	fmt.Println("The page shows:", text[2:len(text)-2])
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
	C.webview_set_title(window, C.CString("Hello"))
	C.webview_set_size(window, 800, 600, 0)
	C.webview_bind(window, C.CString("closeWindow"), C.callback(C.closeWindow), window)
	C.webview_init(window, C.CString("window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));"))
	C.webview_set_html(window, C.CString(string(html)))
	fmt.Println("Window created: Hello")
	C.webview_run(window) // until closeWindow ends it
	C.webview_destroy(window)
	fmt.Println("Window closed")
}
