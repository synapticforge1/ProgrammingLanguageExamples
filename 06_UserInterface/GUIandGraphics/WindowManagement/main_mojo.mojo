# Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
from std.ffi import OwnedDLHandle
from std.memory import UnsafePointer
from std.os import getenv


def cstr(s: String) -> List[UInt8]:
    var b = List[UInt8](s.as_bytes())
    b.append(0)
    return b^


def library() raises -> OwnedDLHandle:
    """Verify.ts gives the path of the library it built; otherwise the system looks for it by name."""
    return OwnedDLHandle(getenv("EXAMPLE_LIBRARY", "libwebview.so"))


def yes(value: Int32) -> String:
    return "true" if value != 0 else "false"


# Does each thing once and prints what the system then reports.
# The window_ functions are in window.cc, which verify.ts builds into the library.
def run_steps(id: Int, arguments: Int, window: Int) abi("C"):
    try:
        var webview = library()
        var handle = webview.call["webview_get_window", Int](window)
        webview.call["window_hide"](handle)
        print("Window hidden: visible=", yes(webview.call["window_visible", Int32](handle)), sep="")
        webview.call["window_show"](handle)
        print("Window shown: visible=", yes(webview.call["window_visible", Int32](handle)), sep="")
        webview.call["window_minimize"](handle)
        print("Window minimized: minimized=", yes(webview.call["window_minimized", Int32](handle)), sep="")
        webview.call["window_restore"](handle)
        print("Window restored: minimized=", yes(webview.call["window_minimized", Int32](handle)), " maximized=", yes(webview.call["window_maximized", Int32](handle)), sep="")
        webview.call["window_maximize"](handle)
        print("Window maximized: maximized=", yes(webview.call["window_maximized", Int32](handle)), sep="")
        webview.call["window_restore"](handle)
        print("Window restored: minimized=", yes(webview.call["window_minimized", Int32](handle)), " maximized=", yes(webview.call["window_maximized", Int32](handle)), sep="")
        webview.call["window_move"](handle, Int32(100), Int32(80))
        print("Window moved: x=", webview.call["window_x", Int32](handle), " y=", webview.call["window_y", Int32](handle), sep="")
        webview.call["window_resize"](handle, Int32(640), Int32(480))
        print("Window resized: width=", webview.call["window_width", Int32](handle), " height=", webview.call["window_height", Int32](handle), sep="")
        var script = cstr("setTimeout(uiTerminate, 1000)")
        _ = webview.call["webview_eval", Int32](window, script.unsafe_ptr())
    except e:
        print(e)


# The three buttons of the page.
def maximize(id: Int, arguments: Int, window: Int) abi("C"):
    try:
        var webview = library()
        var handle = webview.call["webview_get_window", Int](window)
        if webview.call["window_maximized", Int32](handle) != 0:
            webview.call["window_restore"](handle)
        else:
            webview.call["window_maximize"](handle)
    except e:
        print(e)


def minimize(id: Int, arguments: Int, window: Int) abi("C"):
    try:
        var webview = library()
        webview.call["window_minimize"](webview.call["webview_get_window", Int](window))
    except e:
        print(e)


def terminate(id: Int, arguments: Int, window: Int) abi("C"):
    try:
        _ = library().call["webview_terminate", Int32](window)
    except e:
        print(e)


def main() raises:
    var html: String
    with open("rsc/index.html", "r") as file:
        html = file.read()
    var webview = library()
    var window = webview.call["webview_create", Int](Int32(0), Int(0))
    if window == 0:
        print("Window not created")
        return
    var title = cstr("Universal Window Manager")
    var script = cstr("window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));")
    var page = cstr(html)
    _ = webview.call["webview_set_title", Int32](window, title.unsafe_ptr())
    _ = webview.call["webview_set_size", Int32](window, Int32(800), Int32(600), Int32(0))
    var steps_name = cstr("runSteps")
    _ = webview.call["webview_bind", Int32](window, steps_name.unsafe_ptr(), run_steps, window)
    var maximize_name = cstr("uiMaximize")
    _ = webview.call["webview_bind", Int32](window, maximize_name.unsafe_ptr(), maximize, window)
    var minimize_name = cstr("uiMinimize")
    _ = webview.call["webview_bind", Int32](window, minimize_name.unsafe_ptr(), minimize, window)
    var terminate_name = cstr("uiTerminate")
    _ = webview.call["webview_bind", Int32](window, terminate_name.unsafe_ptr(), terminate, window)
    _ = webview.call["webview_init", Int32](window, script.unsafe_ptr())
    _ = webview.call["webview_set_html", Int32](window, page.unsafe_ptr())
    print("Window created: Universal Window Manager")
    var handle = webview.call["webview_get_window", Int](window)
    _ = webview.call["webview_run", Int32](window)  # until terminate ends it
    _ = webview.call["webview_destroy", Int32](window)
    print("Window closed: exists=", yes(webview.call["window_exists", Int32](handle)), sep="")
