# Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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


# The page's arguments arrive as a JSON list, here ["..."].
def close_window(id: Int, arguments: Int, window: Int) abi("C"):
    var text = String(unsafe_from_utf8_ptr=UnsafePointer[UInt8, MutAnyOrigin](unsafe_from_address=arguments))
    print("The page shows:", text.replace('["', "").replace('"]', ""))
    try:
        _ = library().call["webview_terminate", Int32](window)
    except:
        print("The library is gone")


def main() raises:
    var html: String
    with open("rsc/index.html", "r") as file:
        html = file.read()
    var webview = library()
    var window = webview.call["webview_create", Int](Int32(0), Int(0))
    if window == 0:
        print("Window not created")
        return
    var title = cstr("Hello")
    var name = cstr("closeWindow")
    var script = cstr("window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));")
    var page = cstr(html)
    _ = webview.call["webview_set_title", Int32](window, title.unsafe_ptr())
    _ = webview.call["webview_set_size", Int32](window, Int32(800), Int32(600), Int32(0))
    _ = webview.call["webview_bind", Int32](window, name.unsafe_ptr(), close_window, window)
    _ = webview.call["webview_init", Int32](window, script.unsafe_ptr())
    _ = webview.call["webview_set_html", Int32](window, page.unsafe_ptr())
    print("Window created: Hello")
    _ = webview.call["webview_run", Int32](window)  # until close_window ends it
    _ = webview.call["webview_destroy", Int32](window)
    print("Window closed")
