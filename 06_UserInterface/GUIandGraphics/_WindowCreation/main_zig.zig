// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (Rosetta Code has no Zig solution; D67: a real window through the Win32 API). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
extern "user32" fn CreateWindowExW(ex: u32, class: [*:0]const u16, name: [*:0]const u16, style: u32, x: i32, y: i32, cx: i32, cy: i32, parent: ?*anyopaque, menu: ?*anyopaque, inst: ?*anyopaque, param: ?*anyopaque) callconv(.winapi) ?*anyopaque;
extern "user32" fn GetWindowTextW(h: ?*anyopaque, buf: [*]u16, n: i32) callconv(.winapi) i32;
extern "user32" fn PeekMessageW(msg: *Msg, h: ?*anyopaque, lo: u32, hi: u32, remove: u32) callconv(.winapi) i32;
extern "user32" fn TranslateMessage(msg: *const Msg) callconv(.winapi) i32;
extern "user32" fn DispatchMessageW(msg: *const Msg) callconv(.winapi) isize;
extern "user32" fn SendMessageW(h: ?*anyopaque, m: u32, wp: usize, lp: isize) callconv(.winapi) isize;
extern "user32" fn IsWindow(h: ?*anyopaque) callconv(.winapi) i32;
extern "kernel32" fn GetTickCount64() callconv(.winapi) u64;
extern "kernel32" fn Sleep(ms: u32) callconv(.winapi) void;

const Msg = extern struct { hwnd: ?*anyopaque, message: u32, wParam: usize, lParam: isize, time: u32, x: i32, y: i32 };

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;

    const WS_OVERLAPPEDWINDOW: u32 = 0x00CF0000;
    const WS_VISIBLE: u32 = 0x10000000;
    const win = CreateWindowExW(0, std.unicode.utf8ToUtf16LeStringLiteral("STATIC"), std.unicode.utf8ToUtf16LeStringLiteral("Hello"), WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100, 400, 300, null, null, null, null);
    if (win == null) {
        try out.print("Window not created\n", .{});
        try out.flush();
        return;
    }
    var title: [64]u16 = undefined;
    const n: usize = @intCast(GetWindowTextW(win, &title, 64));
    try out.print("Window created: {f}\n", .{std.unicode.fmtUtf16Le(title[0..n])});
    try out.flush();

    // keep the window open for about a second, handling its messages
    const end = GetTickCount64() + 1000;
    var msg: Msg = undefined;
    while (GetTickCount64() < end) {
        while (PeekMessageW(&msg, null, 0, 0, 1) != 0) {
            _ = TranslateMessage(&msg);
            _ = DispatchMessageW(&msg);
        }
        Sleep(10);
    }

    _ = SendMessageW(win, 0x0010, 0, 0); // WM_CLOSE: the request to close
    try out.print("{s}\n", .{if (IsWindow(win) != 0) "Window still open" else "Window closed"});
    try out.flush();
}
