// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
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

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
fn submit(_id &char, arguments &char, window voidptr) {
	all := unsafe { cstring_to_vstring(arguments) }
	number, text := all[2..all.len - 2].split_once('","') or { '0', '' }
	println('String entered: ${text}')
	println('Integer entered: ${number.int()}')
	C.webview_terminate(window)
}

fn main() {
	html := os.read_file('rsc/index.html')!
	window := C.webview_create(0, unsafe { nil })
	if window == unsafe { nil } {
		println('Window not created')
		exit(1)
	}
	C.webview_set_title(window, c'Input Example')
	C.webview_set_size(window, 400, 300, 0)
	C.webview_bind(window, c'uiSubmit', submit, window)
	C.webview_init(window, c"window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });")
	C.webview_set_html(window, &char(html.str))
	println('Window created')
	C.webview_run(window) // until submit ends it
	C.webview_destroy(window)
	println('Window closed')
}
