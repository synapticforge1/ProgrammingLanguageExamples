// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Adapted from main_go.go, which is the Rosetta Code Go solution (GFDL 1.3) with a Win32/WGL window. TinyGo has no syscall.LazyDLL, so the Win32 and OpenGL functions are declared through cgo here. Task text: GFDL 1.3. See ATTRIBUTION.md.

package main

/*
// No import libraries are linked: the Win32 and OpenGL functions are loaded at run time.
void *LoadLibraryA(const char *name);
void *GetProcAddress(void *module, const char *name);
void Sleep(unsigned ms);

typedef struct {
	unsigned style;
	void *wndProc;
	int clsExtra, wndExtra;
	void *inst, *icon, *cursor, *bg;
	const unsigned short *menuName, *className;
} WndClass;

static void *u32, *g32, *gl32;
static void *(*pGetModuleHandleW)(const unsigned short *);
static unsigned short (*pRegisterClassW)(const void *);
static int (*pAdjustWindowRect)(int *, unsigned, int);
static void *(*pCreateWindowExW)(unsigned, const unsigned short *, const unsigned short *, unsigned, int, int, int, int, void *, void *, void *, void *);
static void *(*pGetDC)(void *);
static int (*pReleaseDC)(void *, void *);
static int (*pDestroyWindow)(void *);
static int (*pPeekMessageW)(void *, void *, unsigned, unsigned, unsigned);
static long long (*pDispatchMessageW)(const void *);
static int (*pChoosePixelFormat)(void *, const void *);
static int (*pSetPixelFormat)(void *, int, const void *);
static int (*pSwapBuffers)(void *);
static void *(*pwglCreateContext)(void *);
static int (*pwglMakeCurrent)(void *, void *);
static int (*pwglDeleteContext)(void *);
static void (*pglClearColor)(float, float, float, float);
static void (*pglClear)(unsigned);
static void (*pglShadeModel)(unsigned);
static void (*pglLoadIdentity)(void);
static void (*pglTranslatef)(float, float, float);
static void (*pglBegin)(unsigned);
static void (*pglEnd)(void);
static void (*pglColor3f)(float, float, float);
static void (*pglVertex2f)(float, float);
static void (*pglFlush)(void);
static void (*pglViewport)(int, int, int, int);
static void (*pglMatrixMode)(unsigned);
static void (*pglOrtho)(double, double, double, double, double, double);
static void (*pglReadPixels)(int, int, int, int, unsigned, unsigned, void *);
static void (*pglGetIntegerv)(unsigned, int *);

#define LOAD(var, mod, name) var = (void *)GetProcAddress(mod, name)
static void load(void) {
	u32 = LoadLibraryA("user32.dll");
	g32 = LoadLibraryA("gdi32.dll");
	gl32 = LoadLibraryA("opengl32.dll");
	LOAD(pGetModuleHandleW, LoadLibraryA("kernel32.dll"), "GetModuleHandleW");
	LOAD(pRegisterClassW, u32, "RegisterClassW");
	LOAD(pAdjustWindowRect, u32, "AdjustWindowRect");
	LOAD(pCreateWindowExW, u32, "CreateWindowExW");
	LOAD(pGetDC, u32, "GetDC");
	LOAD(pReleaseDC, u32, "ReleaseDC");
	LOAD(pDestroyWindow, u32, "DestroyWindow");
	LOAD(pPeekMessageW, u32, "PeekMessageW");
	LOAD(pDispatchMessageW, u32, "DispatchMessageW");
	LOAD(pChoosePixelFormat, g32, "ChoosePixelFormat");
	LOAD(pSetPixelFormat, g32, "SetPixelFormat");
	LOAD(pSwapBuffers, g32, "SwapBuffers");
	LOAD(pwglCreateContext, gl32, "wglCreateContext");
	LOAD(pwglMakeCurrent, gl32, "wglMakeCurrent");
	LOAD(pwglDeleteContext, gl32, "wglDeleteContext");
	LOAD(pglClearColor, gl32, "glClearColor");
	LOAD(pglClear, gl32, "glClear");
	LOAD(pglShadeModel, gl32, "glShadeModel");
	LOAD(pglLoadIdentity, gl32, "glLoadIdentity");
	LOAD(pglTranslatef, gl32, "glTranslatef");
	LOAD(pglBegin, gl32, "glBegin");
	LOAD(pglEnd, gl32, "glEnd");
	LOAD(pglColor3f, gl32, "glColor3f");
	LOAD(pglVertex2f, gl32, "glVertex2f");
	LOAD(pglFlush, gl32, "glFlush");
	LOAD(pglViewport, gl32, "glViewport");
	LOAD(pglMatrixMode, gl32, "glMatrixMode");
	LOAD(pglOrtho, gl32, "glOrtho");
	LOAD(pglReadPixels, gl32, "glReadPixels");
	LOAD(pglGetIntegerv, gl32, "glGetIntegerv");
}

// Wrappers that cgo can call.
static void *makeWindow(const unsigned short *class, const unsigned short *title, int width, int height) {
	void *inst = pGetModuleHandleW(0);
	// A window class whose window procedure is the system's default one, so no callback is needed.
	WndClass wc = {0};
	wc.wndProc = (void *)GetProcAddress(u32, "DefWindowProcW");
	wc.inst = inst;
	wc.className = class;
	pRegisterClassW(&wc);
	int rect[4] = {0, 0, width, height};
	pAdjustWindowRect(rect, 0xCF0000, 0);
	return pCreateWindowExW(0, class, title, 0xCF0000 | 0x10000000, 100, 100, rect[2] - rect[0], rect[3] - rect[1], 0, 0, inst, 0);
}
static void *GetDC(void *hwnd) { return pGetDC(hwnd); }
static int ReleaseDC(void *hwnd, void *hdc) { return pReleaseDC(hwnd, hdc); }
static int DestroyWindow(void *hwnd) { return pDestroyWindow(hwnd); }
static void pump(void) {
	char msg[48];
	while (pPeekMessageW(msg, 0, 0, 0, 1)) pDispatchMessageW(msg);
}
static int pixelFormat(void *hdc) {
	char pfd[40] = {0};
	*(unsigned short *)(pfd + 0) = 40;
	*(unsigned short *)(pfd + 2) = 1;
	*(unsigned *)(pfd + 4) = 0x4 | 0x20 | 0x1;
	pfd[9] = 32;
	pfd[23] = 24;
	return pSetPixelFormat(hdc, pChoosePixelFormat(hdc, pfd), pfd);
}
static int SwapBuffers(void *hdc) { return pSwapBuffers(hdc); }
static void *wglCreateContext(void *hdc) { return pwglCreateContext(hdc); }
static int wglMakeCurrent(void *hdc, void *rc) { return pwglMakeCurrent(hdc, rc); }
static int wglDeleteContext(void *rc) { return pwglDeleteContext(rc); }
static void glClearColor(float r, float g, float b, float a) { pglClearColor(r, g, b, a); }
static void glClear(unsigned mask) { pglClear(mask); }
static void glShadeModel(unsigned mode) { pglShadeModel(mode); }
static void glLoadIdentity(void) { pglLoadIdentity(); }
static void glTranslatef(float x, float y, float z) { pglTranslatef(x, y, z); }
static void glBegin(unsigned mode) { pglBegin(mode); }
static void glEnd(void) { pglEnd(); }
static void glColor3f(float r, float g, float b) { pglColor3f(r, g, b); }
static void glVertex2f(float x, float y) { pglVertex2f(x, y); }
static void glFlush(void) { pglFlush(); }
static void glViewport(int x, int y, int w, int h) { pglViewport(x, y, w, h); }
static void glMatrixMode(unsigned mode) { pglMatrixMode(mode); }
static void glOrtho(double l, double r, double b, double t, double n, double f) { pglOrtho(l, r, b, t, n, f); }
static void glReadPixels(int x, int y, int w, int h, unsigned format, unsigned type, void *data) { pglReadPixels(x, y, w, h, format, type, data); }
static void glGetIntegerv(unsigned name, int *data) { pglGetIntegerv(name, data); }
*/
import "C"

import (
	"fmt"
	"os"
	"runtime"
	"unsafe"
)

// Window dimensions.
const (
	Width  = 640
	Height = 480
)

const (
	COLOR_BUFFER_BIT = 0x4000
	DEPTH_BUFFER_BIT = 0x100
	SMOOTH           = 0x1D01
	TRIANGLES        = 4
	PROJECTION       = 0x1701
	MODELVIEW        = 0x1700
	RGB              = 0x1907
	UNSIGNED_BYTE    = 0x1401
	VIEWPORT         = 0x0BA2
)

// resize resizes the viewport to the specified dimensions.
func resize(width, height int) {
	C.glViewport(0, 0, C.int(width), C.int(height))
	C.glMatrixMode(PROJECTION)
	C.glLoadIdentity()
	C.glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
	C.glMatrixMode(MODELVIEW)
}

// draw draws the triangle.
func draw() {
	C.glClearColor(0.2, 0.2, 0.2, 0.0)
	C.glClear(COLOR_BUFFER_BIT | DEPTH_BUFFER_BIT)

	C.glShadeModel(SMOOTH)

	C.glLoadIdentity()
	C.glTranslatef(-15.0, -15.0, 0.0)

	C.glBegin(TRIANGLES)

	C.glColor3f(1.0, 0.0, 0.0)
	C.glVertex2f(0.0, 0.0)

	C.glColor3f(0.0, 1.0, 0.0)
	C.glVertex2f(30.0, 0.0)

	C.glColor3f(0.0, 0.0, 1.0)
	C.glVertex2f(0.0, 30.0)

	C.glEnd()

	C.glFlush()
}

// pixel returns the colour of the pixel at (x, y), counted from the bottom left of the window.
func pixel(x, y int) [3]int {
	var p [4]byte
	C.glReadPixels(C.int(x), C.int(y), 1, 1, RGB, UNSIGNED_BYTE, unsafe.Pointer(&p[0]))
	return [3]int{int(p[0]), int(p[1]), int(p[2])}
}

func abs(a int) int {
	if a < 0 {
		return -a
	}
	return a
}

// name classifies a colour. The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
func name(c [3]int) string {
	r, g, b := c[0], c[1], c[2]
	switch {
	case r > 192 && g < 64 && b < 64:
		return "red"
	case g > 192 && r < 64 && b < 64:
		return "green"
	case b > 192 && r < 64 && g < 64:
		return "blue"
	case abs(r-g) <= 4 && abs(g-b) <= 4 && r > 70 && r < 100:
		return "grey"
	}
	return "other"
}

func utf16(s string) *C.ushort {
	u := make([]uint16, 0, len(s)+1)
	for _, c := range s {
		u = append(u, uint16(c))
	}
	u = append(u, 0)
	return (*C.ushort)(unsafe.Pointer(&u[0]))
}

func main() {
	runtime.LockOSThread()

	C.load()
	hwnd := C.makeWindow(utf16("GLTriangle"), utf16("Triangle"), Width, Height)
	fmt.Println("Window created: Triangle")

	hdc := C.GetDC(hwnd)
	C.pixelFormat(hdc)
	rc := C.wglCreateContext(hdc)
	C.wglMakeCurrent(hdc, rc)
	if rc != nil {
		fmt.Println("OpenGL context created")
	} else {
		fmt.Println("OpenGL context failed")
	}

	// Initiate viewport.
	resize(Width, Height)

	var viewport [4]C.int
	var red, green, blue, centre, outside [3]int
	for frame := 0; frame < 60; frame++ {
		draw()
		if frame == 0 {
			C.glGetIntegerv(VIEWPORT, &viewport[0])
			red, green, blue = pixel(170, 130), pixel(460, 125), pixel(165, 340)
			centre, outside = pixel(267, 200), pixel(600, 400)
		}
		C.SwapBuffers(hdc)
		C.pump()
		C.Sleep(16)
	}
	fmt.Printf("Viewport: %d %d %d %d\n", viewport[0], viewport[1], viewport[2], viewport[3])
	fmt.Printf("Pixel near red vertex: %s\n", name(red))
	fmt.Printf("Pixel near green vertex: %s\n", name(green))
	fmt.Printf("Pixel near blue vertex: %s\n", name(blue))
	fmt.Printf("Pixel at centroid: %s\n", name(centre))
	fmt.Printf("Pixel outside triangle: %d %d %d\n", outside[0], outside[1], outside[2])

	C.wglMakeCurrent(nil, nil)
	C.wglDeleteContext(rc)
	C.ReleaseDC(hwnd, hdc)
	C.DestroyWindow(hwnd)
	fmt.Println("Window closed")
	os.Exit(0) // TinyGo reports a stack overflow when main returns after the OpenGL driver has run on its stack
}
