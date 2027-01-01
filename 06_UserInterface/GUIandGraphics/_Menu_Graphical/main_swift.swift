// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
import Foundation

typealias Window = UnsafeMutableRawPointer
typealias Callback = @convention(c) (UnsafePointer<CChar>, UnsafePointer<CChar>, Window?) -> Void
@_silgen_name("webview_create") func webview_create(_ debug: CInt, _ parent: Window?) -> Window?
@_silgen_name("webview_destroy") func webview_destroy(_ window: Window) -> CInt
@_silgen_name("webview_run") func webview_run(_ window: Window) -> CInt
@_silgen_name("webview_terminate") func webview_terminate(_ window: Window?) -> CInt
@_silgen_name("webview_set_title") func webview_set_title(_ window: Window, _ title: UnsafePointer<CChar>) -> CInt
@_silgen_name("webview_set_size") func webview_set_size(_ window: Window, _ width: CInt, _ height: CInt, _ hint: CInt) -> CInt
@_silgen_name("webview_bind")
func webview_bind(_ window: Window, _ name: UnsafePointer<CChar>, _ function: Callback, _ argument: Window?) -> CInt
@_silgen_name("webview_init") func webview_init(_ window: Window, _ script: UnsafePointer<CChar>) -> CInt
@_silgen_name("webview_set_html") func webview_set_html(_ window: Window, _ html: UnsafePointer<CChar>) -> CInt

guard let html = try? String(contentsOfFile: "rsc/index.html", encoding: .utf8) else {
    print("Cannot read rsc/index.html")
    exit(1)
}
guard let window = webview_create(0, nil) else {
    print("Window not created")
    exit(1)
}
_ = webview_set_title(window, "M E N U")
_ = webview_set_size(window, 500, 450, 0)
// The page's arguments arrive as a JSON list, here ["..."].
func first(_ arguments: UnsafePointer<CChar>) -> Substring {
    String(cString: arguments).dropFirst(2).dropLast(2)
}
_ = webview_bind(window, "printLine", { _, arguments, _ in print(first(arguments)) }, nil)
_ = webview_bind(window, "uiSubmit", { _, arguments, window in
    print("You chose : \(first(arguments))")
    _ = webview_terminate(window)
}, window)
_ = webview_init(window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });")
_ = webview_set_html(window, html)
print("Window created: M E N U")
_ = webview_run(window) // until uiSubmit ends it
_ = webview_destroy(window)
print("Window closed")
