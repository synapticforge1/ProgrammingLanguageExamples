// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
fn first(arguments &char) string {
	text := unsafe { cstring_to_vstring(arguments) }
	return text[2..text.len - 2]
}

fn print_line(_id &char, arguments &char, _unused voidptr) {
	println(first(arguments))
}

fn submit(_id &char, arguments &char, window voidptr) {
	println('You chose : ${first(arguments)}')
	C.webview_terminate(window)
}

fn main() {
	html := os.read_file('rsc/index.html')!
	window := C.webview_create(0, unsafe { nil })
	if window == unsafe { nil } {
		println('Window not created')
		exit(1)
	}
	C.webview_set_title(window, c'M E N U')
	C.webview_set_size(window, 500, 450, 0)
	C.webview_bind(window, c'printLine', print_line, window)
	C.webview_bind(window, c'uiSubmit', submit, window)
	C.webview_init(window, c"window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });")
	C.webview_set_html(window, &char(html.str))
	println('Window created: M E N U')
	C.webview_run(window) // until submit ends it
	C.webview_destroy(window)
	println('Window closed')
}
