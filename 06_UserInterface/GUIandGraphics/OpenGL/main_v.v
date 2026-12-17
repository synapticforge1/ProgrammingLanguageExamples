// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import time

// tcc emits no prototypes for the functions declared below, so it would pass floats as doubles, and a program linked
// to gdi32 prints nothing. user32 is linked; gdi32 and the OpenGL functions are found with GetProcAddress and called
// through typed function pointers.
#flag windows -luser32
#include <windows.h>

const gl_color_buffer_bit = u32(0x4000)
const gl_depth_buffer_bit = u32(0x100)
const gl_smooth = u32(0x1D01)
const gl_triangles = u32(4)
const gl_projection = u32(0x1701)
const gl_modelview = u32(0x1700)
const gl_rgb = u32(0x1907)
const gl_unsigned_byte = u32(0x1401)
const gl_viewport = u32(0x0BA2)
const ws_overlappedwindow = u32(0xCF0000)
const ws_visible = u32(0x10000000)

fn C.GetModuleHandleW(name voidptr) voidptr
fn C.DefWindowProcW(hwnd voidptr, msg u32, wparam usize, lparam isize) isize
fn C.RegisterClassW(wc voidptr) u16
fn C.AdjustWindowRect(rect &int, style u32, menu int) int
fn C.CreateWindowExW(ex u32, class voidptr, title voidptr, style u32, x int, y int, w int, h int, parent voidptr, menu voidptr, inst voidptr, param voidptr) voidptr
fn C.GetDC(hwnd voidptr) voidptr
fn C.ReleaseDC(hwnd voidptr, hdc voidptr) int
fn C.DestroyWindow(hwnd voidptr) int
fn C.PeekMessageW(msg voidptr, hwnd voidptr, min u32, max u32, remove u32) int
fn C.DispatchMessageW(msg voidptr) isize
fn C.LoadLibraryA(name &char) voidptr
fn C.GetProcAddress(module voidptr, name &char) voidptr

type ChooseFormatFn = fn (voidptr, voidptr) int

type SetFormatFn = fn (voidptr, int, voidptr) int

type SwapFn = fn (voidptr) int

type HandleFn = fn (voidptr) voidptr

type MakeCurrentFn = fn (voidptr, voidptr) int

type ClearColorFn = fn (f32, f32, f32, f32)

type UintFn = fn (u32)

type VoidFn = fn ()

type Float3Fn = fn (f32, f32, f32)

type Float2Fn = fn (f32, f32)

type ViewportFn = fn (int, int, int, int)

type OrthoFn = fn (f64, f64, f64, f64, f64, f64)

type ReadPixelsFn = fn (int, int, int, int, u32, u32, voidptr)

type GetIntegervFn = fn (u32, &int)

// OpenGL functions, filled in by load_gl.
struct Gl {
mut:
	wgl_create_context HandleFn
	wgl_make_current   MakeCurrentFn
	wgl_delete_context HandleFn
	gl_clear_color     ClearColorFn
	gl_clear           UintFn
	gl_shade_model     UintFn
	gl_load_identity   VoidFn
	gl_translatef      Float3Fn
	gl_begin           UintFn
	gl_end             VoidFn
	gl_color3f         Float3Fn
	gl_vertex2f        Float2Fn
	gl_flush           VoidFn
	gl_viewport        ViewportFn
	gl_matrix_mode     UintFn
	gl_ortho           OrthoFn
	gl_read_pixels     ReadPixelsFn
	gl_get_integerv    GetIntegervFn
}

fn load_gl() Gl {
	mut gl := Gl{}
	m := C.LoadLibraryA(c'opengl32.dll')
	gl.wgl_create_context = HandleFn(C.GetProcAddress(m, c'wglCreateContext'))
	gl.wgl_make_current = MakeCurrentFn(C.GetProcAddress(m, c'wglMakeCurrent'))
	gl.wgl_delete_context = HandleFn(C.GetProcAddress(m, c'wglDeleteContext'))
	gl.gl_clear_color = ClearColorFn(C.GetProcAddress(m, c'glClearColor'))
	gl.gl_clear = UintFn(C.GetProcAddress(m, c'glClear'))
	gl.gl_shade_model = UintFn(C.GetProcAddress(m, c'glShadeModel'))
	gl.gl_load_identity = VoidFn(C.GetProcAddress(m, c'glLoadIdentity'))
	gl.gl_translatef = Float3Fn(C.GetProcAddress(m, c'glTranslatef'))
	gl.gl_begin = UintFn(C.GetProcAddress(m, c'glBegin'))
	gl.gl_end = VoidFn(C.GetProcAddress(m, c'glEnd'))
	gl.gl_color3f = Float3Fn(C.GetProcAddress(m, c'glColor3f'))
	gl.gl_vertex2f = Float2Fn(C.GetProcAddress(m, c'glVertex2f'))
	gl.gl_flush = VoidFn(C.GetProcAddress(m, c'glFlush'))
	gl.gl_viewport = ViewportFn(C.GetProcAddress(m, c'glViewport'))
	gl.gl_matrix_mode = UintFn(C.GetProcAddress(m, c'glMatrixMode'))
	gl.gl_ortho = OrthoFn(C.GetProcAddress(m, c'glOrtho'))
	gl.gl_read_pixels = ReadPixelsFn(C.GetProcAddress(m, c'glReadPixels'))
	gl.gl_get_integerv = GetIntegervFn(C.GetProcAddress(m, c'glGetIntegerv'))
	return gl
}

struct WndClass {
mut:
	style      u32
	wnd_proc   voidptr
	cls_extra  int
	wnd_extra  int
	inst       voidptr
	icon       voidptr
	cursor     voidptr
	background voidptr
	menu_name  voidptr
	class_name voidptr
}

struct PixelFormatDescriptor {
mut:
	size       u16
	version    u16
	flags      u32
	pixel_type u8
	color_bits u8
	rest       [30]u8
}

fn paint(gl Gl) {
	gl.gl_clear_color(0.2, 0.2, 0.2, 0.0)
	gl.gl_clear(gl_color_buffer_bit | gl_depth_buffer_bit)

	gl.gl_shade_model(gl_smooth)

	gl.gl_load_identity()
	gl.gl_translatef(-15.0, -15.0, 0.0)

	gl.gl_begin(gl_triangles)
	gl.gl_color3f(1.0, 0.0, 0.0)
	gl.gl_vertex2f(0.0, 0.0)
	gl.gl_color3f(0.0, 1.0, 0.0)
	gl.gl_vertex2f(30.0, 0.0)
	gl.gl_color3f(0.0, 0.0, 1.0)
	gl.gl_vertex2f(0.0, 30.0)
	gl.gl_end()

	gl.gl_flush()
}

fn reshape(gl Gl, width int, height int) {
	gl.gl_viewport(0, 0, width, height)
	gl.gl_matrix_mode(gl_projection)
	gl.gl_load_identity()
	gl.gl_ortho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
	gl.gl_matrix_mode(gl_modelview)
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
fn pixel(gl Gl, x int, y int) []int {
	mut p := [4]u8{}
	gl.gl_read_pixels(x, y, 1, 1, gl_rgb, gl_unsigned_byte, &p[0])
	return [int(p[0]), int(p[1]), int(p[2])]
}

fn abs_int(a int) int {
	return if a < 0 { -a } else { a }
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
fn name(c []int) string {
	r, g, b := c[0], c[1], c[2]
	if r > 192 && g < 64 && b < 64 {
		return 'red'
	}
	if g > 192 && r < 64 && b < 64 {
		return 'green'
	}
	if b > 192 && r < 64 && g < 64 {
		return 'blue'
	}
	if abs_int(r - g) <= 4 && abs_int(g - b) <= 4 && r > 70 && r < 100 {
		return 'grey'
	}
	return 'other'
}

fn wide(s string) voidptr {
	mut u := []u16{len: s.len + 1}
	for i, c in s {
		u[i] = u16(c)
	}
	return voidptr(u.data)
}

fn main() {
	gl := load_gl()

	// A window class whose window procedure is the system's default one, so no callback is needed.
	inst := C.GetModuleHandleW(unsafe { nil })
	class := wide('GLTriangle')
	wc := WndClass{
		wnd_proc:   voidptr(C.DefWindowProcW)
		inst:       inst
		class_name: class
	}
	C.RegisterClassW(&wc)
	mut r := [0, 0, 640, 480]!
	C.AdjustWindowRect(&r[0], ws_overlappedwindow, 0)
	hwnd := C.CreateWindowExW(0, class, wide('Triangle'), ws_overlappedwindow | ws_visible, 100,
		100, r[2] - r[0], r[3] - r[1], unsafe { nil }, unsafe { nil }, inst, unsafe { nil })
	println('Window created: Triangle')

	gdi32 := C.LoadLibraryA(c'gdi32.dll')
	choose_pixel_format := ChooseFormatFn(C.GetProcAddress(gdi32, c'ChoosePixelFormat'))
	set_pixel_format := SetFormatFn(C.GetProcAddress(gdi32, c'SetPixelFormat'))
	swap_buffers := SwapFn(C.GetProcAddress(gdi32, c'SwapBuffers'))

	hdc := C.GetDC(hwnd)
	mut pfd := PixelFormatDescriptor{
		size:       40
		version:    1
		flags:      0x4 | 0x20 | 0x1 // draw to window, support OpenGL, double buffer
		color_bits: 32
	}
	pfd.rest[23 - 10] = 24 // cDepthBits
	set_pixel_format(hdc, choose_pixel_format(hdc, &pfd), &pfd)
	rc := gl.wgl_create_context(hdc)
	gl.wgl_make_current(hdc, rc)
	println(if rc != unsafe { nil } { 'OpenGL context created' } else { 'OpenGL context failed' })

	reshape(gl, 640, 480)
	mut viewport := [4]int{}
	mut red := []int{}
	mut green := []int{}
	mut blue := []int{}
	mut centre := []int{}
	mut outside := []int{}
	for frame in 0 .. 60 {
		paint(gl)
		if frame == 0 {
			gl.gl_get_integerv(gl_viewport, &viewport[0])
			red = pixel(gl, 170, 130)
			green = pixel(gl, 460, 125)
			blue = pixel(gl, 165, 340)
			centre = pixel(gl, 267, 200)
			outside = pixel(gl, 600, 400)
		}
		swap_buffers(hdc)
		msg := [48]u8{}
		for C.PeekMessageW(&msg[0], unsafe { nil }, 0, 0, 1) != 0 {
			C.DispatchMessageW(&msg[0])
		}
		time.sleep(16 * time.millisecond)
	}
	println('Viewport: ${viewport[0]} ${viewport[1]} ${viewport[2]} ${viewport[3]}')
	println('Pixel near red vertex: ${name(red)}')
	println('Pixel near green vertex: ${name(green)}')
	println('Pixel near blue vertex: ${name(blue)}')
	println('Pixel at centroid: ${name(centre)}')
	println('Pixel outside triangle: ${outside[0]} ${outside[1]} ${outside[2]}')

	gl.wgl_make_current(unsafe { nil }, unsafe { nil })
	gl.wgl_delete_context(rc)
	C.ReleaseDC(hwnd, hdc)
	C.DestroyWindow(hwnd)
	println('Window closed')
}
