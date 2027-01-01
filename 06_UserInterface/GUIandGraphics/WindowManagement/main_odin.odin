// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
package main

import "base:runtime"
import "core:c"
import "core:fmt"
import "core:os"
import "core:strings"

foreign import webview "system:webview"

Callback :: proc "c" (id, arguments: cstring, window: rawptr)

foreign webview {
	webview_create :: proc "c" (debug: c.int, parent: rawptr) -> rawptr ---
	webview_destroy :: proc "c" (window: rawptr) -> c.int ---
	webview_run :: proc "c" (window: rawptr) -> c.int ---
	webview_terminate :: proc "c" (window: rawptr) -> c.int ---
	webview_set_title :: proc "c" (window: rawptr, title: cstring) -> c.int ---
	webview_set_size :: proc "c" (window: rawptr, width, height, hint: c.int) -> c.int ---
	webview_bind :: proc "c" (window: rawptr, name: cstring, function: Callback, argument: rawptr) -> c.int ---
	webview_init :: proc "c" (window: rawptr, script: cstring) -> c.int ---
	webview_set_html :: proc "c" (window: rawptr, html: cstring) -> c.int ---
	webview_get_window :: proc "c" (window: rawptr) -> rawptr ---
	webview_eval :: proc "c" (window: rawptr, script: cstring) -> c.int ---
	// These functions are in window.cc, which verify.ts builds into the library.
	window_visible :: proc "c" (handle: rawptr) -> c.int ---
	window_minimized :: proc "c" (handle: rawptr) -> c.int ---
	window_maximized :: proc "c" (handle: rawptr) -> c.int ---
	window_x :: proc "c" (handle: rawptr) -> c.int ---
	window_y :: proc "c" (handle: rawptr) -> c.int ---
	window_width :: proc "c" (handle: rawptr) -> c.int ---
	window_height :: proc "c" (handle: rawptr) -> c.int ---
	window_exists :: proc "c" (handle: rawptr) -> c.int ---
	window_hide :: proc "c" (handle: rawptr) ---
	window_show :: proc "c" (handle: rawptr) ---
	window_minimize :: proc "c" (handle: rawptr) ---
	window_maximize :: proc "c" (handle: rawptr) ---
	window_restore :: proc "c" (handle: rawptr) ---
	window_move :: proc "c" (handle: rawptr, x, y: c.int) ---
	window_resize :: proc "c" (handle: rawptr, width, height: c.int) ---
}

HTML :: #load("rsc/index.html", string)

// Does each thing once and prints what the system then reports.
run_steps :: proc "c" (id, arguments: cstring, window: rawptr) {
	context = runtime.default_context()
	handle := webview_get_window(window)
	window_hide(handle)
	fmt.printfln("Window hidden: visible=%v", window_visible(handle) != 0)
	window_show(handle)
	fmt.printfln("Window shown: visible=%v", window_visible(handle) != 0)
	window_minimize(handle)
	fmt.printfln("Window minimized: minimized=%v", window_minimized(handle) != 0)
	window_restore(handle)
	fmt.printfln("Window restored: minimized=%v maximized=%v", window_minimized(handle) != 0, window_maximized(handle) != 0)
	window_maximize(handle)
	fmt.printfln("Window maximized: maximized=%v", window_maximized(handle) != 0)
	window_restore(handle)
	fmt.printfln("Window restored: minimized=%v maximized=%v", window_minimized(handle) != 0, window_maximized(handle) != 0)
	window_move(handle, 100, 80)
	fmt.printfln("Window moved: x=%v y=%v", window_x(handle), window_y(handle))
	window_resize(handle, 640, 480)
	fmt.printfln("Window resized: width=%v height=%v", window_width(handle), window_height(handle))
	webview_eval(window, "setTimeout(uiTerminate, 1000)")
}

// The three buttons of the page.
maximize :: proc "c" (id, arguments: cstring, window: rawptr) {
	handle := webview_get_window(window)
	if window_maximized(handle) != 0 {
		window_restore(handle)
	} else {
		window_maximize(handle)
	}
}

minimize :: proc "c" (id, arguments: cstring, window: rawptr) {
	window_minimize(webview_get_window(window))
}

terminate :: proc "c" (id, arguments: cstring, window: rawptr) {
	webview_terminate(window)
}

main :: proc() {
	window := webview_create(0, nil)
	if window == nil {
		fmt.println("Window not created")
		os.exit(1)
	}
	html := strings.clone_to_cstring(HTML)
	webview_set_title(window, "Universal Window Manager")
	webview_set_size(window, 800, 600, 0)
	webview_bind(window, "runSteps", run_steps, window)
	webview_bind(window, "uiMaximize", maximize, window)
	webview_bind(window, "uiMinimize", minimize, window)
	webview_bind(window, "uiTerminate", terminate, window)
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));")
	webview_set_html(window, html)
	fmt.println("Window created: Universal Window Manager")
	handle := webview_get_window(window)
	webview_run(window) // until terminate ends it
	webview_destroy(window)
	fmt.printfln("Window closed: exists=%v", window_exists(handle) != 0)
}
