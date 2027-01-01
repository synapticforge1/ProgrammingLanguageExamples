// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
void printLine(char *id, char *arguments, void *unused); // the Go functions below
void submit(char *id, char *arguments, void *window);
*/
import "C"

import (
	"fmt"
	"os"
	"runtime"
	"unsafe"
)

// The page's arguments arrive as a JSON list, here ["..."].
func first(arguments *C.char) string {
	text := C.GoString(arguments)
	return text[2 : len(text)-2]
}

//export printLine
func printLine(id, arguments *C.char, unused unsafe.Pointer) {
	fmt.Println(first(arguments))
}

//export submit
func submit(id, arguments *C.char, window unsafe.Pointer) {
	fmt.Println("You chose :", first(arguments))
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
	C.webview_set_title(window, C.CString("M E N U"))
	C.webview_set_size(window, 500, 450, 0)
	C.webview_bind(window, C.CString("printLine"), C.callback(C.printLine), window)
	C.webview_bind(window, C.CString("uiSubmit"), C.callback(C.submit), window)
	C.webview_init(window, C.CString("window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });"))
	C.webview_set_html(window, C.CString(string(html)))
	fmt.Println("Window created: M E N U")
	C.webview_run(window) // until submit ends it
	C.webview_destroy(window)
	fmt.Println("Window closed")
}
