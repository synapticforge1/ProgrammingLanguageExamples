// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// user32, gdi32 and opengl32 are loaded at run time (LoadLibrary), because compile-run links only kernel32 and the C runtime.
module opengl_triangle;
import std::io;
import std::math;

extern fn void* _load_library(char* name) @cname("LoadLibraryA");
extern fn void* _get_proc_address(void* lib, char* name) @cname("GetProcAddress");
extern fn void _sleep(uint ms) @cname("Sleep");

const uint GL_COLOR_BUFFER_BIT = 0x4000;
const uint GL_DEPTH_BUFFER_BIT = 0x100;
const uint GL_SMOOTH = 0x1D01;
const uint GL_TRIANGLES = 4;
const uint GL_PROJECTION = 0x1701;
const uint GL_MODELVIEW = 0x1700;
const uint GL_RGB = 0x1907;
const uint GL_UNSIGNED_BYTE = 0x1401;
const uint GL_VIEWPORT = 0x0BA2;
const uint WS_OVERLAPPEDWINDOW = 0xCF0000;
const uint WS_VISIBLE = 0x10000000;

struct WndClass
{
	uint style;
	void* wnd_proc;
	int cls_extra;
	int wnd_extra;
	void* inst;
	void* icon;
	void* cursor;
	void* background;
	void* menu_name;
	void* class_name;
}

struct Rect
{
	int left, top, right, bottom;
}

struct PixelFormatDescriptor
{
	ushort size;
	ushort version;
	uint flags;
	char pixel_type;
	char color_bits;
	char[30] rest;
}

alias GetModuleHandleFn = fn void*(void*);
alias RegisterClassFn = fn ushort(WndClass*);
alias AdjustRectFn = fn int(Rect*, uint, int);
alias CreateWindowFn = fn void*(uint, void*, void*, uint, int, int, int, int, void*, void*, void*, void*);
alias HandleFn = fn void*(void*);
alias ReleaseDCFn = fn int(void*, void*);
alias PeekMessageFn = fn int(char*, void*, uint, uint, uint);
alias DispatchMessageFn = fn long(char*);
alias ChooseFormatFn = fn int(void*, PixelFormatDescriptor*);
alias SetFormatFn = fn int(void*, int, PixelFormatDescriptor*);
alias MakeCurrentFn = fn int(void*, void*);

alias ClearColorFn = fn void(float, float, float, float);
alias UintFn = fn void(uint);
alias VoidFn = fn void();
alias Float3Fn = fn void(float, float, float);
alias Float2Fn = fn void(float, float);
alias ViewportFn = fn void(int, int, int, int);
alias OrthoFn = fn void(double, double, double, double, double, double);
alias ReadPixelsFn = fn void(int, int, int, int, uint, uint, char*);
alias GetIntegervFn = fn void(uint, int*);

GetModuleHandleFn getModuleHandle;
RegisterClassFn registerClass;
AdjustRectFn adjustRect;
CreateWindowFn createWindow;
HandleFn getDC;
ReleaseDCFn releaseDC;
HandleFn destroyWindow;
PeekMessageFn peekMessage;
DispatchMessageFn dispatchMessage;
ChooseFormatFn choosePixelFormat;
SetFormatFn setPixelFormat;
HandleFn swapBuffers;
HandleFn wglCreateContext;
MakeCurrentFn wglMakeCurrent;
HandleFn wglDeleteContext;
ClearColorFn glClearColor;
UintFn glClear;
UintFn glShadeModel;
VoidFn glLoadIdentity;
Float3Fn glTranslatef;
UintFn glBegin;
VoidFn glEnd;
Float3Fn glColor3f;
Float2Fn glVertex2f;
VoidFn glFlush;
ViewportFn glViewport;
UintFn glMatrixMode;
OrthoFn glOrtho;
ReadPixelsFn glReadPixels;
GetIntegervFn glGetIntegerv;

fn void paint()
{
	glClearColor(0.2f, 0.2f, 0.2f, 0.0f);
	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

	glShadeModel(GL_SMOOTH);

	glLoadIdentity();
	glTranslatef(-15.0f, -15.0f, 0.0f);

	glBegin(GL_TRIANGLES);
	glColor3f(1.0f, 0.0f, 0.0f);
	glVertex2f(0.0f, 0.0f);
	glColor3f(0.0f, 1.0f, 0.0f);
	glVertex2f(30.0f, 0.0f);
	glColor3f(0.0f, 0.0f, 1.0f);
	glVertex2f(0.0f, 30.0f);
	glEnd();

	glFlush();
}

fn void reshape(int width, int height)
{
	glViewport(0, 0, width, height);
	glMatrixMode(GL_PROJECTION);
	glLoadIdentity();
	glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
	glMatrixMode(GL_MODELVIEW);
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
fn int[3] pixel(int x, int y)
{
	char[4] p;
	glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, &p);
	return { p[0], p[1], p[2] };
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
fn String name(int[3] c)
{
	int r = c[0];
	int g = c[1];
	int b = c[2];
	if (r > 192 && g < 64 && b < 64) return "red";
	if (g > 192 && r < 64 && b < 64) return "green";
	if (b > 192 && r < 64 && g < 64) return "blue";
	if (math::abs(r - g) <= 4 && math::abs(g - b) <= 4 && r > 70 && r < 100) return "grey";
	return "other";
}

fn Char16* wide(String s)
{
	// The names used here are ASCII, so each byte is one UTF-16 unit.
	Char16[] u = mem::talloc_array(Char16, s.len + 1);
	foreach (i, c : s) u[i] = c;
	u[s.len] = 0;
	return u.ptr;
}

fn int main()
{
	void* user32 = _load_library("user32.dll");
	void* gdi32 = _load_library("gdi32.dll");
	void* gl32 = _load_library("opengl32.dll");
	getModuleHandle = (GetModuleHandleFn)_get_proc_address(_load_library("kernel32.dll"), "GetModuleHandleW");
	registerClass = (RegisterClassFn)_get_proc_address(user32, "RegisterClassW");
	adjustRect = (AdjustRectFn)_get_proc_address(user32, "AdjustWindowRect");
	createWindow = (CreateWindowFn)_get_proc_address(user32, "CreateWindowExW");
	getDC = (HandleFn)_get_proc_address(user32, "GetDC");
	releaseDC = (ReleaseDCFn)_get_proc_address(user32, "ReleaseDC");
	destroyWindow = (HandleFn)_get_proc_address(user32, "DestroyWindow");
	peekMessage = (PeekMessageFn)_get_proc_address(user32, "PeekMessageW");
	dispatchMessage = (DispatchMessageFn)_get_proc_address(user32, "DispatchMessageW");
	choosePixelFormat = (ChooseFormatFn)_get_proc_address(gdi32, "ChoosePixelFormat");
	setPixelFormat = (SetFormatFn)_get_proc_address(gdi32, "SetPixelFormat");
	swapBuffers = (HandleFn)_get_proc_address(gdi32, "SwapBuffers");
	wglCreateContext = (HandleFn)_get_proc_address(gl32, "wglCreateContext");
	wglMakeCurrent = (MakeCurrentFn)_get_proc_address(gl32, "wglMakeCurrent");
	wglDeleteContext = (HandleFn)_get_proc_address(gl32, "wglDeleteContext");
	glClearColor = (ClearColorFn)_get_proc_address(gl32, "glClearColor");
	glClear = (UintFn)_get_proc_address(gl32, "glClear");
	glShadeModel = (UintFn)_get_proc_address(gl32, "glShadeModel");
	glLoadIdentity = (VoidFn)_get_proc_address(gl32, "glLoadIdentity");
	glTranslatef = (Float3Fn)_get_proc_address(gl32, "glTranslatef");
	glBegin = (UintFn)_get_proc_address(gl32, "glBegin");
	glEnd = (VoidFn)_get_proc_address(gl32, "glEnd");
	glColor3f = (Float3Fn)_get_proc_address(gl32, "glColor3f");
	glVertex2f = (Float2Fn)_get_proc_address(gl32, "glVertex2f");
	glFlush = (VoidFn)_get_proc_address(gl32, "glFlush");
	glViewport = (ViewportFn)_get_proc_address(gl32, "glViewport");
	glMatrixMode = (UintFn)_get_proc_address(gl32, "glMatrixMode");
	glOrtho = (OrthoFn)_get_proc_address(gl32, "glOrtho");
	glReadPixels = (ReadPixelsFn)_get_proc_address(gl32, "glReadPixels");
	glGetIntegerv = (GetIntegervFn)_get_proc_address(gl32, "glGetIntegerv");

	// A window class whose window procedure is the system's default one, so no callback is needed.
	void* inst = getModuleHandle(null);
	Char16* class = wide("GLTriangle");
	WndClass wc;
	wc.wnd_proc = _get_proc_address(user32, "DefWindowProcW");
	wc.inst = inst;
	wc.class_name = class;
	registerClass(&wc);
	Rect r = { 0, 0, 640, 480 };
	adjustRect(&r, WS_OVERLAPPEDWINDOW, 0);
	void* hwnd = createWindow(0, class, wide("Triangle"), WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100,
		r.right - r.left, r.bottom - r.top, null, null, inst, null);
	io::printn("Window created: Triangle");

	void* hdc = getDC(hwnd);
	PixelFormatDescriptor pfd;
	pfd.size = 40;
	pfd.version = 1;
	pfd.flags = 0x4 | 0x20 | 0x1; // draw to window, support OpenGL, double buffer
	pfd.color_bits = 32;
	pfd.rest[23 - 10] = 24; // cDepthBits
	setPixelFormat(hdc, choosePixelFormat(hdc, &pfd), &pfd);
	void* rc = wglCreateContext(hdc);
	wglMakeCurrent(hdc, rc);
	io::printn(rc ? "OpenGL context created" : "OpenGL context failed");

	reshape(640, 480);
	int[4] viewport;
	int[3] red, green, blue, centre, outside;
	for (int frame = 0; frame < 60; frame++)
	{
		paint();
		if (frame == 0)
		{
			glGetIntegerv(GL_VIEWPORT, &viewport);
			red = pixel(170, 130);
			green = pixel(460, 125);
			blue = pixel(165, 340);
			centre = pixel(267, 200);
			outside = pixel(600, 400);
		}
		swapBuffers(hdc);
		char[48] msg;
		while (peekMessage(&msg, null, 0, 0, 1)) dispatchMessage(&msg);
		_sleep(16);
	}
	io::printfn("Viewport: %d %d %d %d", viewport[0], viewport[1], viewport[2], viewport[3]);
	io::printfn("Pixel near red vertex: %s", name(red));
	io::printfn("Pixel near green vertex: %s", name(green));
	io::printfn("Pixel near blue vertex: %s", name(blue));
	io::printfn("Pixel at centroid: %s", name(centre));
	io::printfn("Pixel outside triangle: %d %d %d", outside[0], outside[1], outside[2]);

	wglMakeCurrent(null, null);
	wglDeleteContext(rc);
	releaseDC(hwnd, hdc);
	destroyWindow(hwnd);
	io::printn("Window closed");
	return 0;
}
