# Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
# Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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


@Callback
def close_window(_id, arguments, window):
    """The page's arguments arrive as a JSON list."""
    print("The page shows:", json.loads(arguments)[0])
    webview.webview_terminate(window)


with open("rsc/index.html", encoding="utf-8") as file:
    html = file.read()
window = webview.webview_create(0, None)
if not window:
    sys.exit("Window not created")
webview.webview_set_title(window, b"Hello")
webview.webview_set_size(window, 800, 600, 0)
webview.webview_bind(window, b"closeWindow", close_window, window)
webview.webview_init(window, b"window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));")
webview.webview_set_html(window, html.encode())
print("Window created: Hello")
webview.webview_run(window)  # until close_window ends it
webview.webview_destroy(window)
print("Window closed")
