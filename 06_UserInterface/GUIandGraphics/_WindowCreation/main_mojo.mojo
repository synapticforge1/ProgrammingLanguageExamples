# Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# A real X11 window in WSL (WSLg): libX11 is loaded with std.ffi.OwnedDLHandle (D81), as the Swift and Vala versions do.
# Mojo has no global variables, so the BadWindow error handler does nothing and the read-back uses the zero status
# that XGetWindowAttributes returns for a destroyed window instead of a flag set in the handler.
from std.ffi import OwnedDLHandle, external_call
from std.memory import alloc, dealloc, Layout


def cstr(s: String) -> List[UInt8]:
    var b = List[UInt8](s.as_bytes())
    b.append(0)
    return b^


def on_error(display: Int, event: Int) abi("C") -> Int32:
    return 0


def main() raises:
    var x11: OwnedDLHandle
    try:
        x11 = OwnedDLHandle("libX11.so.6")
    except:
        print("Window not created")
        return
    _ = x11.call["XSetErrorHandler", Int](on_error)
    var display = x11.call["XOpenDisplay", Int](Int(0))
    if display == 0:
        print("Window not created")
        return
    var root = x11.call["XDefaultRootWindow", UInt](display)
    var win = x11.call["XCreateSimpleWindow", UInt](
        display, root, Int32(100), Int32(100), UInt32(400), UInt32(300), UInt32(0), UInt(0), UInt(0xFFFFFF)
    )
    var title = cstr("Hello")
    _ = x11.call["XStoreName", Int32](display, win, title.unsafe_ptr())
    _ = x11.call["XMapWindow", Int32](display, win)
    _ = x11.call["XSync", Int32](display, Int32(0))

    var slot = alloc(Layout[Int](count=1))
    var slot_ptr = slot.unsafe_ptr()
    slot_ptr[unsafe_offset=0] = 0
    _ = x11.call["XFetchName", Int32](display, win, slot_ptr)
    var name_addr = slot_ptr[unsafe_offset=0]
    var name = String("")
    if name_addr != 0:
        name = String(unsafe_from_utf8_ptr=UnsafePointer[UInt8, MutAnyOrigin](unsafe_from_address=name_addr))
    dealloc(slot^)
    print("Window created: " + name)

    # keep the window open for about a second
    _ = external_call["usleep", Int32](UInt32(1000000))

    _ = x11.call["XDestroyWindow", Int32](display, win)  # the window goes away
    _ = x11.call["XSync", Int32](display, Int32(0))
    var attrs = alloc(Layout[UInt8](count=256))
    var status = x11.call["XGetWindowAttributes", Int32](display, win, attrs.unsafe_ptr())
    _ = x11.call["XSync", Int32](display, Int32(0))
    dealloc(attrs^)
    print("Window closed" if status == 0 else "Window still open")
    _ = x11.call["XCloseDisplay", Int32](display)
