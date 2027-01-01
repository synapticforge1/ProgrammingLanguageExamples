// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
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
void submit(char *id, char *arguments, void *window); // the Go function below
*/
import "C"

import (
	"fmt"
	"os"
	"runtime"
	"strconv"
	"strings"
	"unsafe"
)

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
//
//export submit
func submit(id, arguments *C.char, window unsafe.Pointer) {
	all := C.GoString(arguments)
	number, text, _ := strings.Cut(all[2:len(all)-2], "\",\"")
	n, _ := strconv.Atoi(number)
	fmt.Println("String entered:", text)
	fmt.Println("Integer entered:", n)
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
	C.webview_set_title(window, C.CString("Input Example"))
	C.webview_set_size(window, 400, 300, 0)
	C.webview_bind(window, C.CString("uiSubmit"), C.callback(C.submit), window)
	C.webview_init(window, C.CString("window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });"))
	C.webview_set_html(window, C.CString(string(html)))
	fmt.Println("Window created")
	C.webview_run(window) // until submit ends it
	C.webview_destroy(window)
	fmt.Println("Window closed")
}
