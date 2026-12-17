// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Adapted from the Rosetta Code Go solution (GFDL 1.3), with the GLFW window replaced by a Win32 window and a WGL context through syscall that closes itself after about a second (D67). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
	"runtime"
	"syscall"
	"time"
	"unsafe"
)

// Window dimensions.
const (
	Width  = 640
	Height = 480
)

const (
	COLOR_BUFFER_BIT    = 0x4000
	DEPTH_BUFFER_BIT    = 0x100
	SMOOTH              = 0x1D01
	TRIANGLES           = 4
	PROJECTION          = 0x1701
	MODELVIEW           = 0x1700
	RGB                 = 0x1907
	UNSIGNED_BYTE       = 0x1401
	VIEWPORT            = 0x0BA2
	WS_OVERLAPPEDWINDOW = 0xCF0000
	WS_VISIBLE          = 0x10000000
)

var (
	user32   = syscall.NewLazyDLL("user32.dll")
	gdi32    = syscall.NewLazyDLL("gdi32.dll")
	kernel32 = syscall.NewLazyDLL("kernel32.dll")
	opengl32 = syscall.NewLazyDLL("opengl32.dll")
)

// The system call stub passes the first four arguments in the integer and the XMM registers alike, so a float
// argument goes in as its bits and OpenGL reads it from the XMM register; later arguments go on the stack.
func f32(f float32) uintptr { return uintptr(math.Float32bits(f)) }
func f64(f float64) uintptr { return uintptr(math.Float64bits(f)) }

func gl(name string, args ...uintptr) uintptr {
	r, _, _ := opengl32.NewProc(name).Call(args...)
	return r
}

func Viewport(x, y, w, h int32) { gl("glViewport", uintptr(x), uintptr(y), uintptr(w), uintptr(h)) }
func MatrixMode(m uintptr)      { gl("glMatrixMode", m) }
func LoadIdentity()             { gl("glLoadIdentity") }
func Ortho(l, r, b, t, n, f float64) {
	gl("glOrtho", f64(l), f64(r), f64(b), f64(t), f64(n), f64(f))
}
func ClearColor(r, g, b, a float32) { gl("glClearColor", f32(r), f32(g), f32(b), f32(a)) }
func Clear(mask uintptr)            { gl("glClear", mask) }
func ShadeModel(m uintptr)          { gl("glShadeModel", m) }
func Translatef(x, y, z float32)    { gl("glTranslatef", f32(x), f32(y), f32(z)) }
func Begin(m uintptr)               { gl("glBegin", m) }
func End()                          { gl("glEnd") }
func Color3f(r, g, b float32)       { gl("glColor3f", f32(r), f32(g), f32(b)) }
func Vertex2f(x, y float32)         { gl("glVertex2f", f32(x), f32(y)) }
func Flush()                        { gl("glFlush") }

// resize resizes the viewport to the specified dimensions.
func resize(width, height int32) {
	Viewport(0, 0, width, height)
	MatrixMode(PROJECTION)
	LoadIdentity()
	Ortho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
	MatrixMode(MODELVIEW)
}

// draw draws the triangle.
func draw() {
	ClearColor(0.2, 0.2, 0.2, 0.0)
	Clear(COLOR_BUFFER_BIT | DEPTH_BUFFER_BIT)

	ShadeModel(SMOOTH)

	LoadIdentity()
	Translatef(-15.0, -15.0, 0.0)

	Begin(TRIANGLES)

	Color3f(1.0, 0.0, 0.0)
	Vertex2f(0.0, 0.0)

	Color3f(0.0, 1.0, 0.0)
	Vertex2f(30.0, 0.0)

	Color3f(0.0, 0.0, 1.0)
	Vertex2f(0.0, 30.0)

	End()

	Flush()
}

// pixel returns the colour of the pixel at (x, y), counted from the bottom left of the window.
func pixel(x, y int) [3]int {
	var p [4]byte
	gl("glReadPixels", uintptr(x), uintptr(y), 1, 1, RGB, UNSIGNED_BYTE, uintptr(unsafe.Pointer(&p[0])))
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

func main() {
	// OpenGL requires a dedicated OS thread.
	runtime.LockOSThread()
	defer runtime.UnlockOSThread()

	call := func(dll *syscall.LazyDLL, name string, args ...uintptr) uintptr {
		r, _, _ := dll.NewProc(name).Call(args...)
		return r
	}
	utf16 := func(s string) uintptr { p, _ := syscall.UTF16PtrFromString(s); return uintptr(unsafe.Pointer(p)) }

	// A window class whose window procedure is the system's default one, so no callback is needed.
	inst := call(kernel32, "GetModuleHandleW", 0)
	var wc struct {
		style                  uint32
		wndProc                uintptr
		clsExtra, wndExtra     int32
		inst, icon, cursor, bg uintptr
		menuName, className    uintptr
	}
	wc.wndProc = user32.NewProc("DefWindowProcW").Addr()
	wc.inst = inst
	wc.className = utf16("GLTriangle")
	call(user32, "RegisterClassW", uintptr(unsafe.Pointer(&wc)))
	rect := [4]int32{0, 0, Width, Height}
	call(user32, "AdjustWindowRect", uintptr(unsafe.Pointer(&rect[0])), WS_OVERLAPPEDWINDOW, 0)
	hwnd := call(user32, "CreateWindowExW", 0, utf16("GLTriangle"), utf16("Triangle"), WS_OVERLAPPEDWINDOW|WS_VISIBLE,
		100, 100, uintptr(rect[2]-rect[0]), uintptr(rect[3]-rect[1]), 0, 0, inst, 0)
	fmt.Println("Window created: Triangle")

	hdc := call(user32, "GetDC", hwnd)
	var pfd [40]byte
	*(*uint16)(unsafe.Pointer(&pfd[0])) = 40
	*(*uint16)(unsafe.Pointer(&pfd[2])) = 1
	*(*uint32)(unsafe.Pointer(&pfd[4])) = 0x4 | 0x20 | 0x1 // draw to window, support OpenGL, double buffer
	pfd[9] = 32                                            // cColorBits
	pfd[23] = 24                                           // cDepthBits
	format := call(gdi32, "ChoosePixelFormat", hdc, uintptr(unsafe.Pointer(&pfd[0])))
	call(gdi32, "SetPixelFormat", hdc, format, uintptr(unsafe.Pointer(&pfd[0])))
	rc := gl("wglCreateContext", hdc)
	gl("wglMakeCurrent", hdc, rc)
	if rc != 0 {
		fmt.Println("OpenGL context created")
	} else {
		fmt.Println("OpenGL context failed")
	}

	// Initiate viewport.
	resize(Width, Height)

	var viewport [4]int32
	var red, green, blue, centre, outside [3]int
	for frame := 0; frame < 60; frame++ {
		draw()
		if frame == 0 {
			gl("glGetIntegerv", VIEWPORT, uintptr(unsafe.Pointer(&viewport[0])))
			red, green, blue = pixel(170, 130), pixel(460, 125), pixel(165, 340)
			centre, outside = pixel(267, 200), pixel(600, 400)
		}
		call(gdi32, "SwapBuffers", hdc)
		var msg [48]byte
		for call(user32, "PeekMessageW", uintptr(unsafe.Pointer(&msg[0])), 0, 0, 0, 1) != 0 {
			call(user32, "DispatchMessageW", uintptr(unsafe.Pointer(&msg[0])))
		}
		time.Sleep(16 * time.Millisecond)
	}
	fmt.Printf("Viewport: %d %d %d %d\n", viewport[0], viewport[1], viewport[2], viewport[3])
	fmt.Printf("Pixel near red vertex: %s\n", name(red))
	fmt.Printf("Pixel near green vertex: %s\n", name(green))
	fmt.Printf("Pixel near blue vertex: %s\n", name(blue))
	fmt.Printf("Pixel at centroid: %s\n", name(centre))
	fmt.Printf("Pixel outside triangle: %d %d %d\n", outside[0], outside[1], outside[2])

	gl("wglMakeCurrent", 0, 0)
	gl("wglDeleteContext", rc)
	call(user32, "ReleaseDC", hwnd, hdc)
	call(user32, "DestroyWindow", hwnd)
	fmt.Println("Window closed")
}
