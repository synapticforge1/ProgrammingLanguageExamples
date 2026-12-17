# Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
# Adapted from the Rosetta Code Python solution (GFDL 1.3), with the GLUT window replaced by a Win32 window and a WGL context through ctypes that closes itself after about a second (D67). See ATTRIBUTION.md.
import ctypes
import time
from ctypes import wintypes as w

user32 = ctypes.WinDLL("user32")
gdi32 = ctypes.WinDLL("gdi32")
kernel32 = ctypes.WinDLL("kernel32")
gl32 = ctypes.WinDLL("opengl32")

GL_COLOR_BUFFER_BIT, GL_DEPTH_BUFFER_BIT, GL_SMOOTH, GL_TRIANGLES = 0x4000, 0x100, 0x1D01, 4
GL_PROJECTION, GL_MODELVIEW, GL_RGB, GL_UNSIGNED_BYTE, GL_VIEWPORT = 0x1701, 0x1700, 0x1907, 0x1401, 0x0BA2


def gl(name, restype, *argtypes):
    f = getattr(gl32, name)
    f.restype, f.argtypes = restype, list(argtypes)
    return f


F, D, U, I = ctypes.c_float, ctypes.c_double, ctypes.c_uint, ctypes.c_int
glClearColor = gl("glClearColor", None, F, F, F, F)
glClear = gl("glClear", None, U)
glShadeModel = gl("glShadeModel", None, U)
glLoadIdentity = gl("glLoadIdentity", None)
glTranslatef = gl("glTranslatef", None, F, F, F)
glBegin = gl("glBegin", None, U)
glEnd = gl("glEnd", None)
glColor3f = gl("glColor3f", None, F, F, F)
glVertex2f = gl("glVertex2f", None, F, F)
glFlush = gl("glFlush", None)
glViewport = gl("glViewport", None, I, I, I, I)
glMatrixMode = gl("glMatrixMode", None, U)
glOrtho = gl("glOrtho", None, D, D, D, D, D, D)
glReadPixels = gl("glReadPixels", None, I, I, I, I, U, U, ctypes.c_void_p)
glGetIntegerv = gl("glGetIntegerv", None, U, ctypes.POINTER(I))
wglCreateContext = gl("wglCreateContext", w.HANDLE, w.HDC)
wglMakeCurrent = gl("wglMakeCurrent", w.BOOL, w.HDC, w.HANDLE)
wglDeleteContext = gl("wglDeleteContext", w.BOOL, w.HANDLE)


def paint():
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


def reshape(width, height):
    glViewport(0, 0, width, height)
    glMatrixMode(GL_PROJECTION)
    glLoadIdentity()
    glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
    glMatrixMode(GL_MODELVIEW)


def pixel(x, y):
    """The colour of the pixel at (x, y), counted from the bottom left of the window."""
    p = (ctypes.c_ubyte * 3)()
    glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p)
    return tuple(p)


def name(c):
    """The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue."""
    r, g, b = c
    if r > 192 and g < 64 and b < 64:
        return "red"
    if g > 192 and r < 64 and b < 64:
        return "green"
    if b > 192 and r < 64 and g < 64:
        return "blue"
    if abs(r - g) <= 4 and abs(g - b) <= 4 and 70 < r < 100:
        return "grey"
    return "other"


class WNDCLASSW(ctypes.Structure):
    _fields_ = [("style", w.UINT), ("lpfnWndProc", ctypes.c_void_p), ("cbClsExtra", I), ("cbWndExtra", I),
                ("hInstance", w.HANDLE), ("hIcon", w.HANDLE), ("hCursor", w.HANDLE), ("hbrBackground", w.HANDLE),
                ("lpszMenuName", w.LPCWSTR), ("lpszClassName", w.LPCWSTR)]


class PIXELFORMATDESCRIPTOR(ctypes.Structure):
    _fields_ = [("nSize", w.WORD), ("nVersion", w.WORD), ("dwFlags", w.DWORD), ("iPixelType", ctypes.c_ubyte),
                ("cColorBits", ctypes.c_ubyte), ("rest", ctypes.c_ubyte * 30)]


kernel32.GetModuleHandleW.restype = w.HANDLE
kernel32.GetModuleHandleW.argtypes = [w.LPCWSTR]
user32.GetDC.restype, user32.GetDC.argtypes = w.HDC, [w.HWND]
user32.CreateWindowExW.restype = w.HWND
user32.CreateWindowExW.argtypes = [w.DWORD, w.LPCWSTR, w.LPCWSTR, w.DWORD, I, I, I, I, w.HWND, w.HANDLE, w.HANDLE, ctypes.c_void_p]
user32.ReleaseDC.argtypes = [w.HWND, w.HDC]
user32.DestroyWindow.argtypes = [w.HWND]
user32.DispatchMessageW.argtypes = [ctypes.c_void_p]
user32.PeekMessageW.argtypes = [ctypes.c_void_p, w.HWND, w.UINT, w.UINT, w.UINT]
gdi32.ChoosePixelFormat.argtypes = [w.HDC, ctypes.c_void_p]
gdi32.SetPixelFormat.argtypes = [w.HDC, I, ctypes.c_void_p]
gdi32.SwapBuffers.argtypes = [w.HDC]
kernel32.GetProcAddress.restype = ctypes.c_void_p
kernel32.GetProcAddress.argtypes = [w.HANDLE, ctypes.c_char_p]

if __name__ == '__main__':
    # A window class whose window procedure is the system's default one, so no callback is needed.
    inst = kernel32.GetModuleHandleW(None)
    wc = WNDCLASSW()
    wc.lpfnWndProc = kernel32.GetProcAddress(user32._handle, b"DefWindowProcW")
    wc.hInstance = inst
    wc.lpszClassName = "GLTriangle"
    user32.RegisterClassW(ctypes.byref(wc))
    r = w.RECT(0, 0, 640, 480)
    user32.AdjustWindowRect(ctypes.byref(r), 0xCF0000, False)
    hwnd = user32.CreateWindowExW(0, "GLTriangle", "Triangle", 0xCF0000 | 0x10000000, 100, 100,
                                  r.right - r.left, r.bottom - r.top, None, None, inst, None)
    print("Window created: Triangle")

    hdc = user32.GetDC(hwnd)
    pfd = PIXELFORMATDESCRIPTOR()
    pfd.nSize, pfd.nVersion = ctypes.sizeof(pfd), 1
    pfd.dwFlags = 0x4 | 0x20 | 0x1  # draw to window, support OpenGL, double buffer
    pfd.iPixelType, pfd.cColorBits = 0, 32
    pfd.rest[23 - 10] = 24  # cDepthBits
    gdi32.SetPixelFormat(hdc, gdi32.ChoosePixelFormat(hdc, ctypes.byref(pfd)), ctypes.byref(pfd))
    rc = wglCreateContext(hdc)
    wglMakeCurrent(hdc, rc)
    print("OpenGL context created" if rc else "OpenGL context failed")

    reshape(640, 480)
    viewport = (I * 4)()
    for frame in range(60):
        paint()
        if frame == 0:
            glGetIntegerv(GL_VIEWPORT, viewport)
            red, green, blue = pixel(170, 130), pixel(460, 125), pixel(165, 340)
            centre, outside = pixel(267, 200), pixel(600, 400)
        gdi32.SwapBuffers(hdc)
        msg = ctypes.create_string_buffer(48)
        while user32.PeekMessageW(msg, None, 0, 0, 1):
            user32.DispatchMessageW(msg)
        time.sleep(0.016)
    print(f"Viewport: {viewport[0]} {viewport[1]} {viewport[2]} {viewport[3]}")
    print(f"Pixel near red vertex: {name(red)}")
    print(f"Pixel near green vertex: {name(green)}")
    print(f"Pixel near blue vertex: {name(blue)}")
    print(f"Pixel at centroid: {name(centre)}")
    print(f"Pixel outside triangle: {outside[0]} {outside[1]} {outside[2]}")

    wglMakeCurrent(None, None)
    wglDeleteContext(rc)
    user32.ReleaseDC(hwnd, hdc)
    user32.DestroyWindow(hwnd)
    print("Window closed")
