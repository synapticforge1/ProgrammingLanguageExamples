// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:sys/windows"
import "core:time"

foreign import user32 "system:User32.lib"
foreign import gdi32 "system:Gdi32.lib"
foreign import opengl32 "system:OpenGL32.lib"

GL_COLOR_BUFFER_BIT :: 0x4000
GL_DEPTH_BUFFER_BIT :: 0x100
GL_SMOOTH :: 0x1D01
GL_TRIANGLES :: 4
GL_PROJECTION :: 0x1701
GL_MODELVIEW :: 0x1700
GL_RGB :: 0x1907
GL_UNSIGNED_BYTE :: 0x1401
GL_VIEWPORT :: 0x0BA2
WS_OVERLAPPEDWINDOW :: 0xCF0000
WS_VISIBLE :: 0x10000000

WndClass :: struct {
	style:      u32,
	wnd_proc:   rawptr,
	cls_extra:  i32,
	wnd_extra:  i32,
	inst:       rawptr,
	icon:       rawptr,
	cursor:     rawptr,
	background: rawptr,
	menu_name:  [^]u16,
	class_name: [^]u16,
}

Rect :: struct {
	left, top, right, bottom: i32,
}

PixelFormatDescriptor :: struct {
	size:       u16,
	version:    u16,
	flags:      u32,
	pixel_type: u8,
	color_bits: u8,
	rest:       [30]u8,
}

@(default_calling_convention = "system")
foreign user32 {
	DefWindowProcW :: proc(hwnd: rawptr, msg: u32, wparam: uintptr, lparam: int) -> int ---
	RegisterClassW :: proc(wc: ^WndClass) -> u16 ---
	AdjustWindowRect :: proc(rect: ^Rect, style: u32, menu: i32) -> i32 ---
	CreateWindowExW :: proc(ex: u32, class: [^]u16, title: [^]u16, style: u32, x, y, w, h: i32, parent, menu, inst, param: rawptr) -> rawptr ---
	GetDC :: proc(hwnd: rawptr) -> rawptr ---
	ReleaseDC :: proc(hwnd: rawptr, hdc: rawptr) -> i32 ---
	DestroyWindow :: proc(hwnd: rawptr) -> i32 ---
	PeekMessageW :: proc(msg: rawptr, hwnd: rawptr, min, max, remove: u32) -> i32 ---
	DispatchMessageW :: proc(msg: rawptr) -> int ---
}

@(default_calling_convention = "system")
foreign gdi32 {
	ChoosePixelFormat :: proc(hdc: rawptr, pfd: ^PixelFormatDescriptor) -> i32 ---
	SetPixelFormat :: proc(hdc: rawptr, format: i32, pfd: ^PixelFormatDescriptor) -> i32 ---
	SwapBuffers :: proc(hdc: rawptr) -> i32 ---
}

@(default_calling_convention = "system")
foreign opengl32 {
	wglCreateContext :: proc(hdc: rawptr) -> rawptr ---
	wglMakeCurrent :: proc(hdc: rawptr, rc: rawptr) -> i32 ---
	wglDeleteContext :: proc(rc: rawptr) -> i32 ---
	glClearColor :: proc(r, g, b, a: f32) ---
	glClear :: proc(mask: u32) ---
	glShadeModel :: proc(mode: u32) ---
	glLoadIdentity :: proc() ---
	glTranslatef :: proc(x, y, z: f32) ---
	glBegin :: proc(mode: u32) ---
	glEnd :: proc() ---
	glColor3f :: proc(r, g, b: f32) ---
	glVertex2f :: proc(x, y: f32) ---
	glFlush :: proc() ---
	glViewport :: proc(x, y, w, h: i32) ---
	glMatrixMode :: proc(mode: u32) ---
	glOrtho :: proc(l, r, b, t, n, f: f64) ---
	glReadPixels :: proc(x, y, w, h: i32, format, type: u32, data: rawptr) ---
	glGetIntegerv :: proc(name: u32, data: ^i32) ---
}

paint :: proc() {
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

reshape :: proc(width, height: i32) {
	glViewport(0, 0, width, height)
	glMatrixMode(GL_PROJECTION)
	glLoadIdentity()
	glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
	glMatrixMode(GL_MODELVIEW)
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
pixel :: proc(x, y: i32) -> [3]int {
	p: [4]u8
	glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, &p)
	return {int(p[0]), int(p[1]), int(p[2])}
}

abs_int :: proc(a: int) -> int {
	return a < 0 ? -a : a
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
name :: proc(c: [3]int) -> string {
	r, g, b := c[0], c[1], c[2]
	if r > 192 && g < 64 && b < 64 {return "red"}
	if g > 192 && r < 64 && b < 64 {return "green"}
	if b > 192 && r < 64 && g < 64 {return "blue"}
	if abs_int(r - g) <= 4 && abs_int(g - b) <= 4 && r > 70 && r < 100 {return "grey"}
	return "other"
}

wide :: proc(s: string) -> [^]u16 {
	return raw_data(windows.utf8_to_utf16(s, context.temp_allocator))
}

main :: proc() {
	// A window class whose window procedure is the system's default one, so no callback is needed.
	inst := windows.GetModuleHandleW(nil)
	class := wide("GLTriangle")
	wc := WndClass {
		wnd_proc   = rawptr(DefWindowProcW),
		inst       = rawptr(inst),
		class_name = class,
	}
	RegisterClassW(&wc)
	r := Rect{0, 0, 640, 480}
	AdjustWindowRect(&r, WS_OVERLAPPEDWINDOW, 0)
	hwnd := CreateWindowExW(0, class, wide("Triangle"), WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100,
		r.right - r.left, r.bottom - r.top, nil, nil, rawptr(inst), nil)
	fmt.println("Window created: Triangle")

	hdc := GetDC(hwnd)
	pfd: PixelFormatDescriptor
	pfd.size = size_of(PixelFormatDescriptor)
	pfd.version = 1
	pfd.flags = 0x4 | 0x20 | 0x1 // draw to window, support OpenGL, double buffer
	pfd.color_bits = 32
	pfd.rest[23 - 10] = 24 // cDepthBits
	SetPixelFormat(hdc, ChoosePixelFormat(hdc, &pfd), &pfd)
	rc := wglCreateContext(hdc)
	wglMakeCurrent(hdc, rc)
	fmt.println(rc != nil ? "OpenGL context created" : "OpenGL context failed")

	reshape(640, 480)
	viewport: [4]i32
	red, green, blue, centre, outside: [3]int
	for frame in 0 ..< 60 {
		paint()
		if frame == 0 {
			glGetIntegerv(GL_VIEWPORT, &viewport[0])
			red = pixel(170, 130)
			green = pixel(460, 125)
			blue = pixel(165, 340)
			centre = pixel(267, 200)
			outside = pixel(600, 400)
		}
		SwapBuffers(hdc)
		msg: [48]u8
		for PeekMessageW(&msg, nil, 0, 0, 1) != 0 {
			DispatchMessageW(&msg)
		}
		time.sleep(16 * time.Millisecond)
	}
	fmt.printfln("Viewport: %d %d %d %d", viewport[0], viewport[1], viewport[2], viewport[3])
	fmt.printfln("Pixel near red vertex: %s", name(red))
	fmt.printfln("Pixel near green vertex: %s", name(green))
	fmt.printfln("Pixel near blue vertex: %s", name(blue))
	fmt.printfln("Pixel at centroid: %s", name(centre))
	fmt.printfln("Pixel outside triangle: %d %d %d", outside[0], outside[1], outside[2])

	wglMakeCurrent(nil, nil)
	wglDeleteContext(rc)
	ReleaseDC(hwnd, hdc)
	DestroyWindow(hwnd)
	fmt.println("Window closed")
}
