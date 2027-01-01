# Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
# The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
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


# The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
def submit(id: Int, arguments: Int, window: Int) abi("C"):
    var all = String(unsafe_from_utf8_ptr=UnsafePointer[UInt8, MutAnyOrigin](unsafe_from_address=arguments))
    var parts = all.replace('["', "").replace('"]', "").split('","')
    print("String entered:", parts[1])
    try:
        print("Integer entered:", atol(parts[0]))
    except:
        print("Not an integer:", parts[0])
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
    var title = cstr("Input Example")
    var name = cstr("uiSubmit")
    var script = cstr("window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });")
    var page = cstr(html)
    _ = webview.call["webview_set_title", Int32](window, title.unsafe_ptr())
    _ = webview.call["webview_set_size", Int32](window, Int32(400), Int32(300), Int32(0))
    _ = webview.call["webview_bind", Int32](window, name.unsafe_ptr(), submit, window)
    _ = webview.call["webview_init", Int32](window, script.unsafe_ptr())
    _ = webview.call["webview_set_html", Int32](window, page.unsafe_ptr())
    print("Window created")
    _ = webview.call["webview_run", Int32](window)  # until submit ends it
    _ = webview.call["webview_destroy", Int32](window)
    print("Window closed")
