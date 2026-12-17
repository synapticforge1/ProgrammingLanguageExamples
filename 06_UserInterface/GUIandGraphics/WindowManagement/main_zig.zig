// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through extern declarations; D67: the window closes itself after a second.
const std = @import("std");

const HWND = ?*anyopaque;
const WNDPROC = *const fn (HWND, u32, usize, isize) callconv(.winapi) isize;
const WNDCLASSEXA = extern struct {
    cbSize: u32,
    style: u32,
    lpfnWndProc: WNDPROC,
    cbClsExtra: i32,
    cbWndExtra: i32,
    hInstance: ?*anyopaque,
    hIcon: ?*anyopaque,
    hCursor: ?*anyopaque,
    hbrBackground: ?*anyopaque,
    lpszMenuName: ?[*:0]const u8,
    lpszClassName: [*:0]const u8,
    hIconSm: ?*anyopaque,
};
const RECT = extern struct { left: i32, top: i32, right: i32, bottom: i32 };
const MSG = extern struct { hwnd: HWND, message: u32, wParam: usize, lParam: isize, time: u32, pt_x: i32, pt_y: i32 };

extern "kernel32" fn GetModuleHandleA(?[*:0]const u8) callconv(.winapi) ?*anyopaque;
extern "kernel32" fn Sleep(u32) callconv(.winapi) void;
extern "user32" fn RegisterClassExA(*const WNDCLASSEXA) callconv(.winapi) u16;
extern "user32" fn CreateWindowExA(u32, [*:0]const u8, [*:0]const u8, u32, i32, i32, i32, i32, HWND, ?*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) HWND;
extern "user32" fn DefWindowProcA(HWND, u32, usize, isize) callconv(.winapi) isize;
extern "user32" fn DestroyWindow(HWND) callconv(.winapi) i32;
extern "user32" fn PostQuitMessage(i32) callconv(.winapi) void;
extern "user32" fn ShowWindow(HWND, i32) callconv(.winapi) i32;
extern "user32" fn UpdateWindow(HWND) callconv(.winapi) i32;
extern "user32" fn MoveWindow(HWND, i32, i32, i32, i32, i32) callconv(.winapi) i32;
extern "user32" fn GetWindowRect(HWND, *RECT) callconv(.winapi) i32;
extern "user32" fn IsWindowVisible(HWND) callconv(.winapi) i32;
extern "user32" fn IsIconic(HWND) callconv(.winapi) i32;
extern "user32" fn IsZoomed(HWND) callconv(.winapi) i32;
extern "user32" fn IsWindow(HWND) callconv(.winapi) i32;
extern "user32" fn SendMessageA(HWND, u32, usize, isize) callconv(.winapi) isize;
extern "user32" fn PeekMessageA(*MSG, HWND, u32, u32, u32) callconv(.winapi) i32;
extern "user32" fn TranslateMessage(*const MSG) callconv(.winapi) i32;
extern "user32" fn DispatchMessageA(*const MSG) callconv(.winapi) isize;

const WM_DESTROY = 0x0002;
const WM_CLOSE = 0x0010;
const WS_OVERLAPPEDWINDOW = 0x00CF0000;
const SW_HIDE = 0;
const SW_MAXIMIZE = 3;
const SW_SHOW = 5;
const SW_MINIMIZE = 6;
const SW_RESTORE = 9;

fn wndProc(hwnd: HWND, msg: u32, wParam: usize, lParam: isize) callconv(.winapi) isize {
    switch (msg) {
        WM_CLOSE => _ = DestroyWindow(hwnd),
        WM_DESTROY => PostQuitMessage(0),
        else => return DefWindowProcA(hwnd, msg, wParam, lParam),
    }
    return 0;
}

fn pump() void {
    var msg: MSG = undefined;
    while (PeekMessageA(&msg, null, 0, 0, 1) != 0) {
        _ = TranslateMessage(&msg);
        _ = DispatchMessageA(&msg);
    }
}

fn tf(b: i32) []const u8 {
    return if (b != 0) "true" else "false";
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;

    const hInstance = GetModuleHandleA(null);
    const class_name: [*:0]const u8 = "weirdWindow";
    const wc = WNDCLASSEXA{
        .cbSize = @sizeOf(WNDCLASSEXA),
        .style = 0,
        .lpfnWndProc = wndProc,
        .cbClsExtra = 0,
        .cbWndExtra = 0,
        .hInstance = hInstance,
        .hIcon = null,
        .hCursor = null,
        .hbrBackground = @ptrFromInt(6), // COLOR_WINDOW + 1
        .lpszMenuName = null,
        .lpszClassName = class_name,
        .hIconSm = null,
    };
    if (RegisterClassExA(&wc) == 0) {
        try out.print("Window registration failed\n", .{});
        try out.flush();
        return;
    }
    const hwnd = CreateWindowExA(0, class_name, "Universal Window Manager", WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, null, null, hInstance, null);
    if (hwnd == null) {
        try out.print("Window creation failed\n", .{});
        try out.flush();
        return;
    }
    _ = ShowWindow(hwnd, SW_SHOW);
    _ = UpdateWindow(hwnd);
    pump();
    try out.print("Window created: Universal Window Manager\n", .{});

    _ = ShowWindow(hwnd, SW_HIDE);
    try out.print("Window hidden: visible={s}\n", .{tf(IsWindowVisible(hwnd))});

    _ = ShowWindow(hwnd, SW_SHOW);
    try out.print("Window shown: visible={s}\n", .{tf(IsWindowVisible(hwnd))});

    _ = ShowWindow(hwnd, SW_MINIMIZE);
    try out.print("Window minimized: minimized={s}\n", .{tf(IsIconic(hwnd))});

    _ = ShowWindow(hwnd, SW_RESTORE);
    try out.print("Window restored: minimized={s} maximized={s}\n", .{ tf(IsIconic(hwnd)), tf(IsZoomed(hwnd)) });

    _ = ShowWindow(hwnd, SW_MAXIMIZE);
    try out.print("Window maximized: maximized={s}\n", .{tf(IsZoomed(hwnd))});

    _ = ShowWindow(hwnd, SW_RESTORE);
    try out.print("Window restored: minimized={s} maximized={s}\n", .{ tf(IsIconic(hwnd)), tf(IsZoomed(hwnd)) });

    var r: RECT = undefined;
    _ = MoveWindow(hwnd, 100, 80, 400, 300, 1);
    _ = GetWindowRect(hwnd, &r);
    try out.print("Window moved: x={d} y={d}\n", .{ r.left, r.top });

    _ = MoveWindow(hwnd, 100, 80, 640, 480, 1);
    _ = GetWindowRect(hwnd, &r);
    try out.print("Window resized: width={d} height={d}\n", .{ r.right - r.left, r.bottom - r.top });

    pump();
    Sleep(1000);

    _ = SendMessageA(hwnd, WM_CLOSE, 0, 0);
    pump();
    try out.print("Window closed: exists={s}\n", .{tf(IsWindow(hwnd))});
    try out.flush();
}
