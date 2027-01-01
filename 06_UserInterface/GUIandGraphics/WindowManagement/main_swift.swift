// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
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
@_silgen_name("webview_get_window") func webview_get_window(_ window: Window?) -> Window?
@_silgen_name("webview_eval") func webview_eval(_ window: Window?, _ script: UnsafePointer<CChar>) -> CInt
// These functions are in window.cc, which verify.ts builds into the library.
@_silgen_name("window_visible") func window_visible(_ handle: Window?) -> CInt
@_silgen_name("window_minimized") func window_minimized(_ handle: Window?) -> CInt
@_silgen_name("window_maximized") func window_maximized(_ handle: Window?) -> CInt
@_silgen_name("window_x") func window_x(_ handle: Window?) -> CInt
@_silgen_name("window_y") func window_y(_ handle: Window?) -> CInt
@_silgen_name("window_width") func window_width(_ handle: Window?) -> CInt
@_silgen_name("window_height") func window_height(_ handle: Window?) -> CInt
@_silgen_name("window_exists") func window_exists(_ handle: Window?) -> CInt
@_silgen_name("window_hide") func window_hide(_ handle: Window?)
@_silgen_name("window_show") func window_show(_ handle: Window?)
@_silgen_name("window_minimize") func window_minimize(_ handle: Window?)
@_silgen_name("window_maximize") func window_maximize(_ handle: Window?)
@_silgen_name("window_restore") func window_restore(_ handle: Window?)
@_silgen_name("window_move") func window_move(_ handle: Window?, _ x: CInt, _ y: CInt)
@_silgen_name("window_resize") func window_resize(_ handle: Window?, _ width: CInt, _ height: CInt)

guard let html = try? String(contentsOfFile: "rsc/index.html", encoding: .utf8) else {
    print("Cannot read rsc/index.html")
    exit(1)
}
guard let window = webview_create(0, nil) else {
    print("Window not created")
    exit(1)
}
_ = webview_set_title(window, "Universal Window Manager")
_ = webview_set_size(window, 800, 600, 0)
// Does each thing once and prints what the system then reports.
_ = webview_bind(window, "runSteps", { _, _, window in
    let handle = webview_get_window(window)
    window_hide(handle)
    print("Window hidden: visible=\(window_visible(handle) != 0)")
    window_show(handle)
    print("Window shown: visible=\(window_visible(handle) != 0)")
    window_minimize(handle)
    print("Window minimized: minimized=\(window_minimized(handle) != 0)")
    window_restore(handle)
    print("Window restored: minimized=\(window_minimized(handle) != 0) maximized=\(window_maximized(handle) != 0)")
    window_maximize(handle)
    print("Window maximized: maximized=\(window_maximized(handle) != 0)")
    window_restore(handle)
    print("Window restored: minimized=\(window_minimized(handle) != 0) maximized=\(window_maximized(handle) != 0)")
    window_move(handle, 100, 80)
    print("Window moved: x=\(window_x(handle)) y=\(window_y(handle))")
    window_resize(handle, 640, 480)
    print("Window resized: width=\(window_width(handle)) height=\(window_height(handle))")
    _ = webview_eval(window, "setTimeout(uiTerminate, 1000)")
}, window)
// The three buttons of the page.
_ = webview_bind(window, "uiMaximize", { _, _, window in
    let handle = webview_get_window(window)
    if window_maximized(handle) != 0 { window_restore(handle) } else { window_maximize(handle) }
}, window)
_ = webview_bind(window, "uiMinimize", { _, _, window in window_minimize(webview_get_window(window)) }, window)
_ = webview_bind(window, "uiTerminate", { _, _, window in _ = webview_terminate(window) }, window)
_ = webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));")
_ = webview_set_html(window, html)
print("Window created: Universal Window Manager")
let handle = webview_get_window(window)
_ = webview_run(window) // until uiTerminate ends it
_ = webview_destroy(window)
print("Window closed: exists=\(window_exists(handle) != 0)")
