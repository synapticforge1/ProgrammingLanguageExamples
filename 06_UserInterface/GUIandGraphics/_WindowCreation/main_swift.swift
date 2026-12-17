// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (Rosetta Code has no Swift solution; D67: a real X11 window in WSL (WSLg), calling libX11 through dlopen because Swift here has no GUI toolkit and no X11 headers). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Glibc

guard let x11 = dlopen("libX11.so.6", RTLD_NOW) else {
    print("Window not created")
    exit(0)
}
func load<T>(_ name: String, _ type: T.Type) -> T {
    return unsafeBitCast(dlsym(x11, name), to: type)
}

typealias Display = OpaquePointer
let XOpenDisplay = load("XOpenDisplay", (@convention(c) (UnsafePointer<CChar>?) -> Display?).self)
let XDefaultRootWindow = load("XDefaultRootWindow", (@convention(c) (Display) -> UInt).self)
let XCreateSimpleWindow = load("XCreateSimpleWindow", (@convention(c) (Display, UInt, Int32, Int32, UInt32, UInt32, UInt32, UInt, UInt) -> UInt).self)
let XStoreName = load("XStoreName", (@convention(c) (Display, UInt, UnsafePointer<CChar>) -> Int32).self)
let XFetchName = load("XFetchName", (@convention(c) (Display, UInt, UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>) -> Int32).self)
let XMapWindow = load("XMapWindow", (@convention(c) (Display, UInt) -> Int32).self)
let XSync = load("XSync", (@convention(c) (Display, Int32) -> Int32).self)
let XDestroyWindow = load("XDestroyWindow", (@convention(c) (Display, UInt) -> Int32).self)
let XGetWindowAttributes = load("XGetWindowAttributes", (@convention(c) (Display, UInt, UnsafeMutableRawPointer) -> Int32).self)
let XSetErrorHandler = load("XSetErrorHandler", (@convention(c) (@convention(c) (OpaquePointer?, OpaquePointer?) -> Int32) -> UnsafeRawPointer?).self)
let XCloseDisplay = load("XCloseDisplay", (@convention(c) (Display) -> Int32).self)

// Asking about a destroyed window raises BadWindow; the handler records it.
var badWindow = false
_ = XSetErrorHandler({ _, _ in badWindow = true; return 0 })

guard let display = XOpenDisplay(nil) else {
    print("Window not created")
    exit(0)
}
let win = XCreateSimpleWindow(display, XDefaultRootWindow(display), 100, 100, 400, 300, 0, 0, 0xFFFFFF)
_ = XStoreName(display, win, "Hello")
_ = XMapWindow(display, win)
_ = XSync(display, 0)

var name: UnsafeMutablePointer<CChar>? = nil
_ = XFetchName(display, win, &name)
print("Window created: " + (name.map { String(cString: $0) } ?? ""))

// keep the window open for about a second
usleep(1_000_000)

_ = XDestroyWindow(display, win)   // the window goes away
_ = XSync(display, 0)
let attrs = UnsafeMutableRawPointer.allocate(byteCount: 256, alignment: 8)
_ = XGetWindowAttributes(display, win, attrs)
_ = XSync(display, 0)
print(badWindow ? "Window closed" : "Window still open")
_ = XCloseDisplay(display)
