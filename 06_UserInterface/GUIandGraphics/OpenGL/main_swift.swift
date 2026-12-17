// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no Swift solution), with X11 and GLX (WSLg) loaded by dlopen in place of Win32 and WGL, closing itself after about a second (D67). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Glibc

typealias Ptr = UnsafeMutableRawPointer

let GL_COLOR_BUFFER_BIT: UInt32 = 0x4000
let GL_DEPTH_BUFFER_BIT: UInt32 = 0x100
let GL_SMOOTH: UInt32 = 0x1D01
let GL_TRIANGLES: UInt32 = 4
let GL_PROJECTION: UInt32 = 0x1701
let GL_MODELVIEW: UInt32 = 0x1700
let GL_RGB: UInt32 = 0x1907
let GL_UNSIGNED_BYTE: UInt32 = 0x1401
let GL_VIEWPORT: UInt32 = 0x0BA2

let x11 = dlopen("libX11.so.6", RTLD_NOW)!
let libGL = dlopen("libGL.so.1", RTLD_NOW)!

func load<T>(_ lib: Ptr, _ name: String, _ type: T.Type) -> T {
    return unsafeBitCast(dlsym(lib, name)!, to: type)
}

let XOpenDisplay = load(x11, "XOpenDisplay", (@convention(c) (UnsafePointer<CChar>?) -> Ptr?).self)
let XDefaultRootWindow = load(x11, "XDefaultRootWindow", (@convention(c) (Ptr) -> UInt).self)
let XDefaultScreen = load(x11, "XDefaultScreen", (@convention(c) (Ptr) -> Int32).self)
let XCreateColormap = load(x11, "XCreateColormap", (@convention(c) (Ptr, UInt, Ptr, Int32) -> UInt).self)
let XCreateWindow = load(x11, "XCreateWindow", (@convention(c) (Ptr, UInt, Int32, Int32, UInt32, UInt32, UInt32, Int32, UInt32, Ptr, UInt, Ptr) -> UInt).self)
let XStoreName = load(x11, "XStoreName", (@convention(c) (Ptr, UInt, UnsafePointer<CChar>) -> Int32).self)
let XMapWindow = load(x11, "XMapWindow", (@convention(c) (Ptr, UInt) -> Int32).self)
let XSync = load(x11, "XSync", (@convention(c) (Ptr, Int32) -> Int32).self)
let XPending = load(x11, "XPending", (@convention(c) (Ptr) -> Int32).self)
let XNextEvent = load(x11, "XNextEvent", (@convention(c) (Ptr, Ptr) -> Int32).self)
let XDestroyWindow = load(x11, "XDestroyWindow", (@convention(c) (Ptr, UInt) -> Int32).self)
let XCloseDisplay = load(x11, "XCloseDisplay", (@convention(c) (Ptr) -> Int32).self)
let glXChooseVisual = load(libGL, "glXChooseVisual", (@convention(c) (Ptr, Int32, UnsafeMutablePointer<Int32>) -> Ptr?).self)
let glXCreateContext = load(libGL, "glXCreateContext", (@convention(c) (Ptr, Ptr, Ptr?, Int32) -> Ptr?).self)
let glXMakeCurrent = load(libGL, "glXMakeCurrent", (@convention(c) (Ptr, UInt, Ptr?) -> Int32).self)
let glXSwapBuffers = load(libGL, "glXSwapBuffers", (@convention(c) (Ptr, UInt) -> Void).self)
let glXDestroyContext = load(libGL, "glXDestroyContext", (@convention(c) (Ptr, Ptr) -> Void).self)
let glClearColor = load(libGL, "glClearColor", (@convention(c) (Float, Float, Float, Float) -> Void).self)
let glClear = load(libGL, "glClear", (@convention(c) (UInt32) -> Void).self)
let glShadeModel = load(libGL, "glShadeModel", (@convention(c) (UInt32) -> Void).self)
let glLoadIdentity = load(libGL, "glLoadIdentity", (@convention(c) () -> Void).self)
let glTranslatef = load(libGL, "glTranslatef", (@convention(c) (Float, Float, Float) -> Void).self)
let glBegin = load(libGL, "glBegin", (@convention(c) (UInt32) -> Void).self)
let glEnd = load(libGL, "glEnd", (@convention(c) () -> Void).self)
let glColor3f = load(libGL, "glColor3f", (@convention(c) (Float, Float, Float) -> Void).self)
let glVertex2f = load(libGL, "glVertex2f", (@convention(c) (Float, Float) -> Void).self)
let glFlush = load(libGL, "glFlush", (@convention(c) () -> Void).self)
let glViewport = load(libGL, "glViewport", (@convention(c) (Int32, Int32, Int32, Int32) -> Void).self)
let glMatrixMode = load(libGL, "glMatrixMode", (@convention(c) (UInt32) -> Void).self)
let glOrtho = load(libGL, "glOrtho", (@convention(c) (Double, Double, Double, Double, Double, Double) -> Void).self)
let glReadPixels = load(libGL, "glReadPixels", (@convention(c) (Int32, Int32, Int32, Int32, UInt32, UInt32, Ptr) -> Void).self)
let glGetIntegerv = load(libGL, "glGetIntegerv", (@convention(c) (UInt32, UnsafeMutablePointer<Int32>) -> Void).self)

func paint() {
    glClearColor(0.2, 0.2, 0.2, 0.0)
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT)

    glShadeModel(GL_SMOOTH)

    glLoadIdentity()
    glTranslatef(-15.0, -15.0, 0.0)

    glBegin(GL_TRIANGLES)
    glColor3f(1.0, 0.0, 0.0)
    glVertex2f(0.0, 0.0)
    glColor3f(0.0, 1.0, 0.0)
    glVertex2f(30.0, 0.0)
    glColor3f(0.0, 0.0, 1.0)
    glVertex2f(0.0, 30.0)
    glEnd()

    glFlush()
}

func reshape(_ width: Int32, _ height: Int32) {
    glViewport(0, 0, width, height)
    glMatrixMode(GL_PROJECTION)
    glLoadIdentity()
    glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
    glMatrixMode(GL_MODELVIEW)
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
func pixel(_ x: Int32, _ y: Int32) -> [Int] {
    var p = [UInt8](repeating: 0, count: 4)
    p.withUnsafeMutableBytes { glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, $0.baseAddress!) }
    return [Int(p[0]), Int(p[1]), Int(p[2])]
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
func name(_ c: [Int]) -> String {
    let r = c[0], g = c[1], b = c[2]
    if r > 192 && g < 64 && b < 64 { return "red" }
    if g > 192 && r < 64 && b < 64 { return "green" }
    if b > 192 && r < 64 && g < 64 { return "blue" }
    if abs(r - g) <= 4 && abs(g - b) <= 4 && r > 70 && r < 100 { return "grey" }
    return "other"
}

guard let dpy = XOpenDisplay(nil) else {
    print("No X display")
    exit(1)
}
let screen = XDefaultScreen(dpy)
let root = XDefaultRootWindow(dpy)
// GLX_RGBA, GLX_DOUBLEBUFFER, GLX_DEPTH_SIZE 24, None
var attribs: [Int32] = [4, 5, 12, 24, 0]
let vi = glXChooseVisual(dpy, screen, &attribs)!
// XVisualInfo: Visual *visual at 0, int depth at 20
let visual = vi.load(as: Ptr.self)
let depth = vi.load(fromByteOffset: 20, as: Int32.self)
let colormap = XCreateColormap(dpy, root, visual, 0)
// XSetWindowAttributes: border_pixel at 24, colormap at 96
var attrs = [UInt8](repeating: 0, count: 112)
attrs.withUnsafeMutableBytes {
    $0.storeBytes(of: colormap, toByteOffset: 96, as: UInt.self)
}
// InputOutput = 1; CWBorderPixel | CWColormap
let win = attrs.withUnsafeMutableBytes {
    XCreateWindow(dpy, root, 0, 0, 640, 480, 0, depth, 1, visual, (1 << 3) | (1 << 13), $0.baseAddress!)
}
_ = XStoreName(dpy, win, "Triangle")
_ = XMapWindow(dpy, win)
_ = XSync(dpy, 0)
print("Window created: Triangle")

let rc = glXCreateContext(dpy, vi, nil, 1)
_ = glXMakeCurrent(dpy, win, rc)
print(rc != nil ? "OpenGL context created" : "OpenGL context failed")

reshape(640, 480)
var viewport = [Int32](repeating: 0, count: 4)
let points: [(Int32, Int32)] = [(170, 130), (460, 125), (165, 340), (267, 200), (600, 400)]
var colours: [[Int]] = []
var event = [UInt8](repeating: 0, count: 192)
for frame in 0..<60 {
    paint()
    if frame == 0 {
        glGetIntegerv(GL_VIEWPORT, &viewport)
        colours = points.map { pixel($0.0, $0.1) }
    }
    glXSwapBuffers(dpy, win)
    while XPending(dpy) > 0 {
        _ = event.withUnsafeMutableBytes { XNextEvent(dpy, $0.baseAddress!) }
    }
    usleep(16000)
}
print("Viewport: \(viewport[0]) \(viewport[1]) \(viewport[2]) \(viewport[3])")
print("Pixel near red vertex: \(name(colours[0]))")
print("Pixel near green vertex: \(name(colours[1]))")
print("Pixel near blue vertex: \(name(colours[2]))")
print("Pixel at centroid: \(name(colours[3]))")
print("Pixel outside triangle: \(colours[4][0]) \(colours[4][1]) \(colours[4][2])")

_ = glXMakeCurrent(dpy, 0, nil)
glXDestroyContext(dpy, rc!)
_ = XDestroyWindow(dpy, win)
_ = XCloseDisplay(dpy)
print("Window closed")
