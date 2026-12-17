// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const GL_COLOR_BUFFER_BIT: u32 = 0x4000;
const GL_DEPTH_BUFFER_BIT: u32 = 0x100;
const GL_SMOOTH: u32 = 0x1D01;
const GL_TRIANGLES: u32 = 4;
const GL_PROJECTION: u32 = 0x1701;
const GL_MODELVIEW: u32 = 0x1700;
const GL_RGB: u32 = 0x1907;
const GL_UNSIGNED_BYTE: u32 = 0x1401;
const GL_VIEWPORT: u32 = 0x0BA2;
const WS_OVERLAPPEDWINDOW: u32 = 0xCF0000;
const WS_VISIBLE: u32 = 0x10000000;

const Handle = ?*anyopaque;

const WndClass = extern struct {
    style: u32 = 0,
    wnd_proc: ?*const anyopaque = null,
    cls_extra: i32 = 0,
    wnd_extra: i32 = 0,
    inst: Handle = null,
    icon: Handle = null,
    cursor: Handle = null,
    background: Handle = null,
    menu_name: ?[*:0]const u16 = null,
    class_name: ?[*:0]const u16 = null,
};

const Rect = extern struct { left: i32, top: i32, right: i32, bottom: i32 };

const PixelFormatDescriptor = extern struct {
    size: u16,
    version: u16,
    flags: u32,
    pixel_type: u8,
    color_bits: u8,
    rest: [30]u8,
};

extern "user32" fn DefWindowProcW(hwnd: Handle, msg: u32, wparam: usize, lparam: isize) callconv(.winapi) isize;
extern "user32" fn RegisterClassW(wc: *const WndClass) callconv(.winapi) u16;
extern "user32" fn AdjustWindowRect(rect: *Rect, style: u32, menu: i32) callconv(.winapi) i32;
extern "user32" fn CreateWindowExW(ex: u32, class: [*:0]const u16, title: [*:0]const u16, style: u32, x: i32, y: i32, w: i32, h: i32, parent: Handle, menu: Handle, inst: Handle, param: Handle) callconv(.winapi) Handle;
extern "user32" fn GetDC(hwnd: Handle) callconv(.winapi) Handle;
extern "user32" fn ReleaseDC(hwnd: Handle, hdc: Handle) callconv(.winapi) i32;
extern "user32" fn DestroyWindow(hwnd: Handle) callconv(.winapi) i32;
extern "user32" fn PeekMessageW(msg: *anyopaque, hwnd: Handle, min: u32, max: u32, remove: u32) callconv(.winapi) i32;
extern "user32" fn DispatchMessageW(msg: *const anyopaque) callconv(.winapi) isize;
extern "gdi32" fn ChoosePixelFormat(hdc: Handle, pfd: *const PixelFormatDescriptor) callconv(.winapi) i32;
extern "gdi32" fn SetPixelFormat(hdc: Handle, format: i32, pfd: *const PixelFormatDescriptor) callconv(.winapi) i32;
extern "gdi32" fn SwapBuffers(hdc: Handle) callconv(.winapi) i32;
extern "kernel32" fn GetModuleHandleW(name: ?[*:0]const u16) callconv(.winapi) Handle;
extern "kernel32" fn Sleep(ms: u32) callconv(.winapi) void;
extern "opengl32" fn wglCreateContext(hdc: Handle) callconv(.winapi) Handle;
extern "opengl32" fn wglMakeCurrent(hdc: Handle, rc: Handle) callconv(.winapi) i32;
extern "opengl32" fn wglDeleteContext(rc: Handle) callconv(.winapi) i32;
extern "opengl32" fn glClearColor(r: f32, g: f32, b: f32, a: f32) callconv(.winapi) void;
extern "opengl32" fn glClear(mask: u32) callconv(.winapi) void;
extern "opengl32" fn glShadeModel(mode: u32) callconv(.winapi) void;
extern "opengl32" fn glLoadIdentity() callconv(.winapi) void;
extern "opengl32" fn glTranslatef(x: f32, y: f32, z: f32) callconv(.winapi) void;
extern "opengl32" fn glBegin(mode: u32) callconv(.winapi) void;
extern "opengl32" fn glEnd() callconv(.winapi) void;
extern "opengl32" fn glColor3f(r: f32, g: f32, b: f32) callconv(.winapi) void;
extern "opengl32" fn glVertex2f(x: f32, y: f32) callconv(.winapi) void;
extern "opengl32" fn glFlush() callconv(.winapi) void;
extern "opengl32" fn glViewport(x: i32, y: i32, w: i32, h: i32) callconv(.winapi) void;
extern "opengl32" fn glMatrixMode(mode: u32) callconv(.winapi) void;
extern "opengl32" fn glOrtho(l: f64, r: f64, b: f64, t: f64, n: f64, f: f64) callconv(.winapi) void;
extern "opengl32" fn glReadPixels(x: i32, y: i32, w: i32, h: i32, format: u32, kind: u32, data: *anyopaque) callconv(.winapi) void;
extern "opengl32" fn glGetIntegerv(name: u32, data: *i32) callconv(.winapi) void;

fn paint() void {
    glClearColor(0.2, 0.2, 0.2, 0.0);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

    glShadeModel(GL_SMOOTH);

    glLoadIdentity();
    glTranslatef(-15.0, -15.0, 0.0);

    glBegin(GL_TRIANGLES);
    glColor3f(1.0, 0.0, 0.0);
    glVertex2f(0.0, 0.0);
    glColor3f(0.0, 1.0, 0.0);
    glVertex2f(30.0, 0.0);
    glColor3f(0.0, 0.0, 1.0);
    glVertex2f(0.0, 30.0);
    glEnd();

    glFlush();
}

fn reshape(width: i32, height: i32) void {
    glViewport(0, 0, width, height);
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
    glMatrixMode(GL_MODELVIEW);
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
fn pixel(x: i32, y: i32) [3]i32 {
    var p = [4]u8{ 0, 0, 0, 0 };
    glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, &p);
    return .{ p[0], p[1], p[2] };
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
fn name(c: [3]i32) []const u8 {
    const r = c[0];
    const g = c[1];
    const b = c[2];
    if (r > 192 and g < 64 and b < 64) return "red";
    if (g > 192 and r < 64 and b < 64) return "green";
    if (b > 192 and r < 64 and g < 64) return "blue";
    if (@abs(r - g) <= 4 and @abs(g - b) <= 4 and r > 70 and r < 100) return "grey";
    return "other";
}

fn wide(comptime s: []const u8) [*:0]const u16 {
    return std.unicode.utf8ToUtf16LeStringLiteral(s);
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // A window class whose window procedure is the system's default one, so no callback is needed.
    const inst = GetModuleHandleW(null);
    const class = wide("GLTriangle");
    const wc = WndClass{ .wnd_proc = &DefWindowProcW, .inst = inst, .class_name = class };
    _ = RegisterClassW(&wc);
    var r = Rect{ .left = 0, .top = 0, .right = 640, .bottom = 480 };
    _ = AdjustWindowRect(&r, WS_OVERLAPPEDWINDOW, 0);
    const hwnd = CreateWindowExW(0, class, wide("Triangle"), WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100, r.right - r.left, r.bottom - r.top, null, null, inst, null);
    try w.print("Window created: Triangle\n", .{});

    const hdc = GetDC(hwnd);
    var pfd = std.mem.zeroes(PixelFormatDescriptor);
    pfd.size = @sizeOf(PixelFormatDescriptor);
    pfd.version = 1;
    pfd.flags = 0x4 | 0x20 | 0x1; // draw to window, support OpenGL, double buffer
    pfd.color_bits = 32;
    pfd.rest[23 - 10] = 24; // cDepthBits
    _ = SetPixelFormat(hdc, ChoosePixelFormat(hdc, &pfd), &pfd);
    const rc = wglCreateContext(hdc);
    _ = wglMakeCurrent(hdc, rc);
    try w.print("{s}\n", .{if (rc != null) "OpenGL context created" else "OpenGL context failed"});

    reshape(640, 480);
    var viewport = [4]i32{ 0, 0, 0, 0 };
    var red = [3]i32{ 0, 0, 0 };
    var green = red;
    var blue = red;
    var centre = red;
    var outside = red;
    var frame: u32 = 0;
    while (frame < 60) : (frame += 1) {
        paint();
        if (frame == 0) {
            glGetIntegerv(GL_VIEWPORT, &viewport[0]);
            red = pixel(170, 130);
            green = pixel(460, 125);
            blue = pixel(165, 340);
            centre = pixel(267, 200);
            outside = pixel(600, 400);
        }
        _ = SwapBuffers(hdc);
        var msg: [48]u8 = undefined;
        while (PeekMessageW(&msg, null, 0, 0, 1) != 0) _ = DispatchMessageW(&msg);
        Sleep(16);
    }
    try w.print("Viewport: {d} {d} {d} {d}\n", .{ viewport[0], viewport[1], viewport[2], viewport[3] });
    try w.print("Pixel near red vertex: {s}\n", .{name(red)});
    try w.print("Pixel near green vertex: {s}\n", .{name(green)});
    try w.print("Pixel near blue vertex: {s}\n", .{name(blue)});
    try w.print("Pixel at centroid: {s}\n", .{name(centre)});
    try w.print("Pixel outside triangle: {d} {d} {d}\n", .{ outside[0], outside[1], outside[2] });

    _ = wglMakeCurrent(null, null);
    _ = wglDeleteContext(rc);
    _ = ReleaseDC(hwnd, hdc);
    _ = DestroyWindow(hwnd);
    try w.print("Window closed\n", .{});
    try w.flush();
}
