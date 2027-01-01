// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
package main

import "base:runtime"
import "core:c"
import "core:fmt"
import "core:os"
import "core:strconv"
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

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
submit :: proc "c" (id, arguments: cstring, window: rawptr) {
	context = runtime.default_context()
	all := string(arguments)
	middle := strings.index(all, "\",\"")
	number, _ := strconv.parse_int(all[2:middle])
	fmt.println("String entered:", all[middle + 3:len(all) - 2])
	fmt.println("Integer entered:", number)
	webview_terminate(window)
}

main :: proc() {
	window := webview_create(0, nil)
	if window == nil {
		fmt.println("Window not created")
		os.exit(1)
	}
	html := strings.clone_to_cstring(HTML)
	webview_set_title(window, "Input Example")
	webview_set_size(window, 400, 300, 0)
	webview_bind(window, "uiSubmit", submit, window)
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });")
	webview_set_html(window, html)
	fmt.println("Window created")
	webview_run(window) // until submit ends it
	webview_destroy(window)
	fmt.println("Window closed")
}
