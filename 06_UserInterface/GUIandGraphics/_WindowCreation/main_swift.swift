// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
_ = webview_set_title(window, "Hello")
_ = webview_set_size(window, 800, 600, 0)
// The page's arguments arrive as a JSON list, here ["..."].
_ = webview_bind(window, "closeWindow", { _, arguments, window in
    print("The page shows: \(String(cString: arguments).dropFirst(2).dropLast(2))")
    _ = webview_terminate(window)
}, window)
_ = webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));")
_ = webview_set_html(window, html)
print("Window created: Hello")
_ = webview_run(window) // until the page closes it
_ = webview_destroy(window)
print("Window closed")
