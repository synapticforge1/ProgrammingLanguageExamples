// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 controls through extern calls (D67); the program fills the fields itself, reads them back and closes after one second.
const std = @import("std");
const W = std.os.windows;

const Msg = extern struct { hwnd: ?*anyopaque, message: u32, wParam: usize, lParam: isize, time: u32, x: i32, y: i32, private: u32 };

extern "user32" fn CreateWindowExW(ex: u32, cls: [*:0]const u16, text: [*:0]const u16, style: u32, x: i32, y: i32, w: i32, h: i32, parent: ?*anyopaque, menu: ?*anyopaque, inst: ?*anyopaque, param: ?*anyopaque) callconv(.winapi) ?*anyopaque;
extern "user32" fn SetWindowTextW(h: ?*anyopaque, text: [*:0]const u16) callconv(.winapi) i32;
extern "user32" fn GetWindowTextW(h: ?*anyopaque, buf: [*]u16, n: i32) callconv(.winapi) i32;
extern "user32" fn ShowWindow(h: ?*anyopaque, cmd: i32) callconv(.winapi) i32;
extern "user32" fn DestroyWindow(h: ?*anyopaque) callconv(.winapi) i32;
extern "user32" fn PeekMessageW(m: *Msg, h: ?*anyopaque, lo: u32, hi: u32, remove: u32) callconv(.winapi) i32;
extern "user32" fn TranslateMessage(m: *const Msg) callconv(.winapi) i32;
extern "user32" fn DispatchMessageW(m: *const Msg) callconv(.winapi) isize;
extern "user32" fn MsgWaitForMultipleObjects(n: u32, handles: ?*anyopaque, all: i32, ms: u32, mask: u32) callconv(.winapi) u32;
extern "kernel32" fn GetTickCount64() callconv(.winapi) u64;

const WS_CHILD: u32 = 0x40000000;
const WS_VISIBLE: u32 = 0x10000000;
const WS_BORDER: u32 = 0x00800000;
const WS_OVERLAPPEDWINDOW: u32 = 0x00CF0000;
const ES_AUTOHSCROLL: u32 = 0x80;
const ES_NUMBER: u32 = 0x2000;

fn make(style: u32, cls: [*:0]const u16, text: [*:0]const u16, x: i32, y: i32, w: i32, h: i32, parent: ?*anyopaque) ?*anyopaque {
    return CreateWindowExW(0, cls, text, style, x, y, w, h, parent, null, null, null);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const child: u32 = WS_CHILD | WS_VISIBLE;
    const win = make(WS_OVERLAPPEDWINDOW | WS_VISIBLE, std.unicode.utf8ToUtf16LeStringLiteral("STATIC"), std.unicode.utf8ToUtf16LeStringLiteral("Insert values"), 100, 100, 360, 180, null);
    _ = make(child, std.unicode.utf8ToUtf16LeStringLiteral("STATIC"), std.unicode.utf8ToUtf16LeStringLiteral("Insert a string"), 10, 14, 110, 22, win);
    const entry = make(child | WS_BORDER | ES_AUTOHSCROLL, std.unicode.utf8ToUtf16LeStringLiteral("EDIT"), std.unicode.utf8ToUtf16LeStringLiteral(""), 130, 10, 200, 24, win);
    _ = make(child, std.unicode.utf8ToUtf16LeStringLiteral("STATIC"), std.unicode.utf8ToUtf16LeStringLiteral("Insert 75000"), 10, 50, 110, 22, win);
    const spin = make(child | WS_BORDER | ES_NUMBER, std.unicode.utf8ToUtf16LeStringLiteral("EDIT"), std.unicode.utf8ToUtf16LeStringLiteral(""), 130, 46, 200, 24, win);
    _ = make(child, std.unicode.utf8ToUtf16LeStringLiteral("BUTTON"), std.unicode.utf8ToUtf16LeStringLiteral("Ok"), 130, 86, 80, 28, win);
    try w.print("Window created\n", .{});

    // The program fills the controls itself (no human at the keyboard).
    _ = SetWindowTextW(entry, std.unicode.utf8ToUtf16LeStringLiteral("Hello, World"));
    _ = SetWindowTextW(spin, std.unicode.utf8ToUtf16LeStringLiteral("75000"));
    _ = ShowWindow(win, 5);

    // Keep the window on screen and serviced for about one second.
    const end = GetTickCount64() + 1000;
    while (GetTickCount64() < end) {
        var msg: Msg = undefined;
        while (PeekMessageW(&msg, null, 0, 0, 1) != 0) {
            _ = TranslateMessage(&msg);
            _ = DispatchMessageW(&msg);
        }
        _ = MsgWaitForMultipleObjects(0, null, 0, 20, 0x04FF);
    }

    // Read the controls back.
    var c: [256]u16 = undefined;
    var n: [64]u16 = undefined;
    const cl: usize = @intCast(GetWindowTextW(entry, &c, 256));
    const nl: usize = @intCast(GetWindowTextW(spin, &n, 64));
    var c8: [512]u8 = undefined;
    var n8: [128]u8 = undefined;
    const cs = c8[0..try std.unicode.utf16LeToUtf8(&c8, c[0..cl])];
    const ns = n8[0..try std.unicode.utf16LeToUtf8(&n8, n[0..nl])];
    const v = try std.fmt.parseInt(i32, ns, 10);
    try w.print("String entered: {s}\n", .{cs});
    try w.print("Integer entered: {d}\n", .{v});

    _ = DestroyWindow(win);
    try w.print("Window closed\n", .{});
    try w.flush();
}
