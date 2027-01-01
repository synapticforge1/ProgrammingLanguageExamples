// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
import os

#flag -lwebview
#include "webview.h"
#include "@DIR/window.h"

fn C.webview_create(debug i32, parent voidptr) voidptr
fn C.webview_destroy(window voidptr) i32
fn C.webview_run(window voidptr) i32
fn C.webview_terminate(window voidptr) i32
fn C.webview_set_title(window voidptr, title &char) i32
fn C.webview_set_size(window voidptr, width i32, height i32, hint i32) i32
fn C.webview_bind(window voidptr, name &char, function voidptr, argument voidptr) i32
fn C.webview_init(window voidptr, script &char) i32
fn C.webview_set_html(window voidptr, html &char) i32
fn C.webview_get_window(window voidptr) voidptr
fn C.webview_eval(window voidptr, script &char) i32
// These functions are in window.cc, which verify.ts builds into the library.
fn C.window_visible(handle voidptr) i32
fn C.window_minimized(handle voidptr) i32
fn C.window_maximized(handle voidptr) i32
fn C.window_x(handle voidptr) i32
fn C.window_y(handle voidptr) i32
fn C.window_width(handle voidptr) i32
fn C.window_height(handle voidptr) i32
fn C.window_exists(handle voidptr) i32
fn C.window_hide(handle voidptr)
fn C.window_show(handle voidptr)
fn C.window_minimize(handle voidptr)
fn C.window_maximize(handle voidptr)
fn C.window_restore(handle voidptr)
fn C.window_move(handle voidptr, x i32, y i32)
fn C.window_resize(handle voidptr, width i32, height i32)

// Does each thing once and prints what the system then reports.
fn run_steps(_id &char, _arguments &char, window voidptr) {
	handle := C.webview_get_window(window)
	C.window_hide(handle)
	println('Window hidden: visible=${C.window_visible(handle) != 0}')
	C.window_show(handle)
	println('Window shown: visible=${C.window_visible(handle) != 0}')
	C.window_minimize(handle)
	println('Window minimized: minimized=${C.window_minimized(handle) != 0}')
	C.window_restore(handle)
	println('Window restored: minimized=${C.window_minimized(handle) != 0} maximized=${C.window_maximized(handle) != 0}')
	C.window_maximize(handle)
	println('Window maximized: maximized=${C.window_maximized(handle) != 0}')
	C.window_restore(handle)
	println('Window restored: minimized=${C.window_minimized(handle) != 0} maximized=${C.window_maximized(handle) != 0}')
	C.window_move(handle, 100, 80)
	println('Window moved: x=${C.window_x(handle)} y=${C.window_y(handle)}')
	C.window_resize(handle, 640, 480)
	println('Window resized: width=${C.window_width(handle)} height=${C.window_height(handle)}')
	C.webview_eval(window, c'setTimeout(uiTerminate, 1000)')
}

// The three buttons of the page.
fn maximize(_id &char, _arguments &char, window voidptr) {
	handle := C.webview_get_window(window)
	if C.window_maximized(handle) != 0 {
		C.window_restore(handle)
	} else {
		C.window_maximize(handle)
	}
}

fn minimize(_id &char, _arguments &char, window voidptr) {
	C.window_minimize(C.webview_get_window(window))
}

fn terminate(_id &char, _arguments &char, window voidptr) {
	C.webview_terminate(window)
}

fn main() {
	html := os.read_file('rsc/index.html')!
	window := C.webview_create(0, unsafe { nil })
	if window == unsafe { nil } {
		println('Window not created')
		exit(1)
	}
	C.webview_set_title(window, c'Universal Window Manager')
	C.webview_set_size(window, 800, 600, 0)
	C.webview_bind(window, c'runSteps', run_steps, window)
	C.webview_bind(window, c'uiMaximize', maximize, window)
	C.webview_bind(window, c'uiMinimize', minimize, window)
	C.webview_bind(window, c'uiTerminate', terminate, window)
	C.webview_init(window, c"window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));")
	C.webview_set_html(window, &char(html.str))
	println('Window created: Universal Window Manager')
	handle := C.webview_get_window(window)
	C.webview_run(window) // until terminate ends it
	C.webview_destroy(window)
	println('Window closed: exists=${C.window_exists(handle) != 0}')
}
