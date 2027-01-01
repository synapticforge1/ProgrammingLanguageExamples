// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
}

HTML :: #load("rsc/index.html", string)

// The page's arguments arrive as a JSON list, here ["..."].
close_window :: proc "c" (id, arguments: cstring, window: rawptr) {
	context = runtime.default_context()
	text := string(arguments)
	fmt.println("The page shows:", text[2:len(text) - 2])
	webview_terminate(window)
}

main :: proc() {
	window := webview_create(0, nil)
	if window == nil {
		fmt.println("Window not created")
		os.exit(1)
	}
	html := strings.clone_to_cstring(HTML)
	webview_set_title(window, "Hello")
	webview_set_size(window, 800, 600, 0)
	webview_bind(window, "closeWindow", close_window, window)
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));")
	webview_set_html(window, html)
	fmt.println("Window created: Hello")
	webview_run(window) // until close_window ends it
	webview_destroy(window)
	fmt.println("Window closed")
}
