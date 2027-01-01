// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
first :: proc(arguments: cstring) -> string {
	text := string(arguments)
	return text[2:len(text) - 2]
}

print_line :: proc "c" (id, arguments: cstring, unused: rawptr) {
	context = runtime.default_context()
	fmt.println(first(arguments))
}

submit :: proc "c" (id, arguments: cstring, window: rawptr) {
	context = runtime.default_context()
	fmt.println("You chose :", first(arguments))
	webview_terminate(window)
}

main :: proc() {
	window := webview_create(0, nil)
	if window == nil {
		fmt.println("Window not created")
		os.exit(1)
	}
	html := strings.clone_to_cstring(HTML)
	webview_set_title(window, "M E N U")
	webview_set_size(window, 500, 450, 0)
	webview_bind(window, "printLine", print_line, window)
	webview_bind(window, "uiSubmit", submit, window)
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });")
	webview_set_html(window, html)
	fmt.println("Window created: M E N U")
	webview_run(window) // until submit ends it
	webview_destroy(window)
	fmt.println("Window closed")
}
