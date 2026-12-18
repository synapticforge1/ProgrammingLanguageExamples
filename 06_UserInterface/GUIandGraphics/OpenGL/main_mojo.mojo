# Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution), with X11 and GLX (WSLg) loaded by std.ffi.OwnedDLHandle in place of Win32 and WGL, closing itself after about a second (D67). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.ffi import OwnedDLHandle, external_call
from std.memory import alloc, dealloc, Layout
from std.time import sleep

comptime GL_COLOR_BUFFER_BIT: UInt32 = 0x4000
comptime GL_DEPTH_BUFFER_BIT: UInt32 = 0x100
comptime GL_SMOOTH: UInt32 = 0x1D01
comptime GL_TRIANGLES: UInt32 = 4
comptime GL_PROJECTION: UInt32 = 0x1701
comptime GL_MODELVIEW: UInt32 = 0x1700
comptime GL_RGB: UInt32 = 0x1907
comptime GL_UNSIGNED_BYTE: UInt32 = 0x1401
comptime GL_VIEWPORT: UInt32 = 0x0BA2


def paint(gl: OwnedDLHandle):
    gl.call["glClearColor"](Float32(0.2), Float32(0.2), Float32(0.2), Float32(0.0))
    gl.call["glClear"](GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT)

    gl.call["glShadeModel"](GL_SMOOTH)

    gl.call["glLoadIdentity"]()
    gl.call["glTranslatef"](Float32(-15.0), Float32(-15.0), Float32(0.0))

    gl.call["glBegin"](GL_TRIANGLES)
    gl.call["glColor3f"](Float32(1.0), Float32(0.0), Float32(0.0))
    gl.call["glVertex2f"](Float32(0.0), Float32(0.0))
    gl.call["glColor3f"](Float32(0.0), Float32(1.0), Float32(0.0))
    gl.call["glVertex2f"](Float32(30.0), Float32(0.0))
    gl.call["glColor3f"](Float32(0.0), Float32(0.0), Float32(1.0))
    gl.call["glVertex2f"](Float32(0.0), Float32(30.0))
    gl.call["glEnd"]()

    gl.call["glFlush"]()


def reshape(gl: OwnedDLHandle, width: Int32, height: Int32):
    gl.call["glViewport"](Int32(0), Int32(0), width, height)
    gl.call["glMatrixMode"](GL_PROJECTION)
    gl.call["glLoadIdentity"]()
    gl.call["glOrtho"](Float64(-30.0), Float64(30.0), Float64(-30.0), Float64(30.0), Float64(-30.0), Float64(30.0))
    gl.call["glMatrixMode"](GL_MODELVIEW)


# The colour of the pixel at (x, y), counted from the bottom left of the window.
def pixel(gl: OwnedDLHandle, x: Int32, y: Int32) -> List[Int]:
    var p = List[UInt8](length=4, fill=0)
    gl.call["glReadPixels"](x, y, Int32(1), Int32(1), GL_RGB, GL_UNSIGNED_BYTE, p.unsafe_ptr())
    return [Int(p[0]), Int(p[1]), Int(p[2])]


# The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
def name(c: List[Int]) -> String:
    var r = c[0]
    var g = c[1]
    var b = c[2]
    if r > 192 and g < 64 and b < 64:
        return "red"
    if g > 192 and r < 64 and b < 64:
        return "green"
    if b > 192 and r < 64 and g < 64:
        return "blue"
    if abs(r - g) <= 4 and abs(g - b) <= 4 and r > 70 and r < 100:
        return "grey"
    return "other"


def main() raises:
    var x11 = OwnedDLHandle("libX11.so.6")
    var gl = OwnedDLHandle("libGL.so.1")

    var dpy = x11.call["XOpenDisplay", Int](Int(0))
    if dpy == 0:
        print("No X display")
        return
    var screen = x11.call["XDefaultScreen", Int32](dpy)
    var root = x11.call["XDefaultRootWindow", UInt64](dpy)
    # GLX_RGBA, GLX_DOUBLEBUFFER, GLX_DEPTH_SIZE 24, None
    var attribs: List[Int32] = [4, 5, 12, 24, 0]
    var vi = gl.call["glXChooseVisual", Int](dpy, screen, attribs.unsafe_ptr())
    # XVisualInfo: Visual *visual at 0, int depth at 20
    var info = List[UInt8](length=24, fill=0)
    _ = external_call["memcpy", Int](Int(info.unsafe_ptr()), vi, 24)
    var visual = Int(0)
    for i in range(8):
        visual |= Int(info[i]) << (8 * i)
    var depth = Int32(Int(info[20]) | (Int(info[21]) << 8) | (Int(info[22]) << 16) | (Int(info[23]) << 24))
    var colormap = x11.call["XCreateColormap", UInt64](dpy, root, visual, Int32(0))
    # XSetWindowAttributes: border_pixel at 24, colormap at 96
    var attrs = List[UInt8](length=112, fill=0)
    for i in range(8):
        attrs[96 + i] = UInt8((colormap >> UInt64(8 * i)) & 0xFF)
    # InputOutput = 1; CWBorderPixel | CWColormap
    var win = x11.call["XCreateWindow", UInt64](
        dpy, root, Int32(0), Int32(0), UInt32(640), UInt32(480), UInt32(0),
        depth, UInt32(1), visual, UInt64((1 << 3) | (1 << 13)), attrs.unsafe_ptr(),
    )
    var title = List[UInt8](String("Triangle").as_bytes())
    title.append(0)
    _ = x11.call["XStoreName", Int32](dpy, win, title.unsafe_ptr())
    _ = x11.call["XMapWindow", Int32](dpy, win)
    _ = x11.call["XSync", Int32](dpy, Int32(0))
    print("Window created: Triangle")

    var rc = gl.call["glXCreateContext", Int](dpy, vi, Int(0), Int32(1))
    _ = gl.call["glXMakeCurrent", Int32](dpy, win, rc)
    print("OpenGL context created" if rc != 0 else "OpenGL context failed")

    reshape(gl, 640, 480)
    var viewport = List[Int32](length=4, fill=0)
    var xs: List[Int32] = [170, 460, 165, 267, 600]
    var ys: List[Int32] = [130, 125, 340, 200, 400]
    var colours = List[List[Int]]()
    var event = List[UInt8](length=192, fill=0)
    for frame in range(60):
        paint(gl)
        if frame == 0:
            gl.call["glGetIntegerv"](GL_VIEWPORT, viewport.unsafe_ptr())
            for i in range(5):
                colours.append(pixel(gl, xs[i], ys[i]))
        gl.call["glXSwapBuffers"](dpy, win)
        while x11.call["XPending", Int32](dpy) > 0:
            _ = x11.call["XNextEvent", Int32](dpy, event.unsafe_ptr())
        sleep(0.016)
    print("Viewport:", viewport[0], viewport[1], viewport[2], viewport[3])
    print("Pixel near red vertex:", name(colours[0]))
    print("Pixel near green vertex:", name(colours[1]))
    print("Pixel near blue vertex:", name(colours[2]))
    print("Pixel at centroid:", name(colours[3]))
    print("Pixel outside triangle:", colours[4][0], colours[4][1], colours[4][2])

    _ = gl.call["glXMakeCurrent", Int32](dpy, UInt64(0), Int(0))
    gl.call["glXDestroyContext"](dpy, rc)
    _ = x11.call["XDestroyWindow", Int32](dpy, win)
    _ = x11.call["XCloseDisplay", Int32](dpy)
    # Mojo destroys a value after its last use: keep libGL loaded until the display is closed, because
    # XCloseDisplay runs GLX shutdown code inside it.
    _ = gl.call["glGetError", UInt32]()
    print("Window closed")
