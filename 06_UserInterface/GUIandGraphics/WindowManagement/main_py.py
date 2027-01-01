# Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
# Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
# Changed (D100): uses the webview library like the other languages (it used the package toga).
import ctypes
import json
import os
import sys
from ctypes import CFUNCTYPE, c_char_p, c_int, c_void_p

# verify.ts gives the path of the library it built; otherwise the system looks for it by name.
NAMES = {"win32": "webview.dll", "darwin": "libwebview.dylib"}
webview = ctypes.CDLL(os.environ.get("EXAMPLE_LIBRARY") or NAMES.get(sys.platform, "libwebview.so"))
Callback = CFUNCTYPE(None, c_char_p, c_char_p, c_void_p)
webview.webview_create.restype = c_void_p
webview.webview_create.argtypes = [c_int, c_void_p]
webview.webview_destroy.argtypes = webview.webview_run.argtypes = webview.webview_terminate.argtypes = [c_void_p]
webview.webview_set_title.argtypes = webview.webview_init.argtypes = webview.webview_set_html.argtypes = [c_void_p, c_char_p]
webview.webview_set_size.argtypes = [c_void_p, c_int, c_int, c_int]
webview.webview_bind.argtypes = [c_void_p, c_char_p, Callback, c_void_p]
webview.webview_get_window.restype = c_void_p
webview.webview_get_window.argtypes = [c_void_p]
webview.webview_eval.argtypes = [c_void_p, c_char_p]
# The window_ functions are in window.cc, which verify.ts builds into the library.
for name in "visible", "minimized", "maximized", "x", "y", "width", "height", "exists", "hide", "show", "minimize", "maximize", "restore":
    getattr(webview, "window_" + name).argtypes = [c_void_p]
for name in "move", "resize":
    getattr(webview, "window_" + name).argtypes = [c_void_p, c_int, c_int]


def yes(value):
    return "true" if value else "false"


@Callback
def run_steps(_id, _arguments, window):
    """Does each thing once and prints what the system then reports."""
    handle = webview.webview_get_window(window)
    webview.window_hide(handle)
    print(f"Window hidden: visible={yes(webview.window_visible(handle))}")
    webview.window_show(handle)
    print(f"Window shown: visible={yes(webview.window_visible(handle))}")
    webview.window_minimize(handle)
    print(f"Window minimized: minimized={yes(webview.window_minimized(handle))}")
    webview.window_restore(handle)
    print(f"Window restored: minimized={yes(webview.window_minimized(handle))} maximized={yes(webview.window_maximized(handle))}")
    webview.window_maximize(handle)
    print(f"Window maximized: maximized={yes(webview.window_maximized(handle))}")
    webview.window_restore(handle)
    print(f"Window restored: minimized={yes(webview.window_minimized(handle))} maximized={yes(webview.window_maximized(handle))}")
    webview.window_move(handle, 100, 80)
    print(f"Window moved: x={webview.window_x(handle)} y={webview.window_y(handle)}")
    webview.window_resize(handle, 640, 480)
    print(f"Window resized: width={webview.window_width(handle)} height={webview.window_height(handle)}")
    webview.webview_eval(window, b"setTimeout(uiTerminate, 1000)")


# The three buttons of the page.
@Callback
def maximize(_id, _arguments, window):
    handle = webview.webview_get_window(window)
    if webview.window_maximized(handle):
        webview.window_restore(handle)
    else:
        webview.window_maximize(handle)


@Callback
def minimize(_id, _arguments, window):
    webview.window_minimize(webview.webview_get_window(window))


@Callback
def terminate(_id, _arguments, window):
    webview.webview_terminate(window)


with open("rsc/index.html", encoding="utf-8") as file:
    html = file.read()
window = webview.webview_create(0, None)
if not window:
    sys.exit("Window not created")
webview.webview_set_title(window, b"Universal Window Manager")
webview.webview_set_size(window, 800, 600, 0)
webview.webview_bind(window, b"runSteps", run_steps, window)
webview.webview_bind(window, b"uiMaximize", maximize, window)
webview.webview_bind(window, b"uiMinimize", minimize, window)
webview.webview_bind(window, b"uiTerminate", terminate, window)
webview.webview_init(window, b"window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));")
webview.webview_set_html(window, html.encode())
print("Window created: Universal Window Manager")
handle = webview.webview_get_window(window)
webview.webview_run(window)  # until terminate ends it
webview.webview_destroy(window)
print("Window closed: exists=" + yes(webview.window_exists(handle)))
