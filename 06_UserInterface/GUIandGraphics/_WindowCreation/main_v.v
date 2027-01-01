// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
import os

#flag -lwebview
#include "webview.h"

fn C.webview_create(debug i32, parent voidptr) voidptr
fn C.webview_destroy(window voidptr) i32
fn C.webview_run(window voidptr) i32
fn C.webview_terminate(window voidptr) i32
fn C.webview_set_title(window voidptr, title &char) i32
fn C.webview_set_size(window voidptr, width i32, height i32, hint i32) i32
fn C.webview_bind(window voidptr, name &char, function voidptr, argument voidptr) i32
fn C.webview_init(window voidptr, script &char) i32
fn C.webview_set_html(window voidptr, html &char) i32

// The page's arguments arrive as a JSON list, here ["..."].
fn close_window(_id &char, arguments &char, window voidptr) {
	text := unsafe { cstring_to_vstring(arguments) }
	println('The page shows: ${text[2..text.len - 2]}')
	C.webview_terminate(window)
}

fn main() {
	html := os.read_file('rsc/index.html')!
	window := C.webview_create(0, unsafe { nil })
	if window == unsafe { nil } {
		println('Window not created')
		exit(1)
	}
	C.webview_set_title(window, c'Hello')
	C.webview_set_size(window, 800, 600, 0)
	C.webview_bind(window, c'closeWindow', close_window, window)
	C.webview_init(window, c"window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));")
	C.webview_set_html(window, &char(html.str))
	println('Window created: Hello')
	C.webview_run(window) // until close_window ends it
	C.webview_destroy(window)
	println('Window closed')
}
