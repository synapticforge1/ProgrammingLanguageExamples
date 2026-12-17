// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through extern declarations; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const W = std.unicode.utf8ToUtf16LeStringLiteral;

const HWND = ?*anyopaque;
const MSG = extern struct { hwnd: HWND, message: u32, wParam: usize, lParam: isize, time: u32, x: i32, y: i32 };

extern "user32" fn CreateWindowExW(u32, [*:0]const u16, [*:0]const u16, u32, i32, i32, i32, i32, ?*anyopaque, ?*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) HWND;
extern "user32" fn CreateMenu() callconv(.winapi) ?*anyopaque;
extern "user32" fn CreatePopupMenu() callconv(.winapi) ?*anyopaque;
extern "user32" fn AppendMenuW(?*anyopaque, u32, usize, [*:0]const u16) callconv(.winapi) i32;
extern "user32" fn SetMenu(HWND, ?*anyopaque) callconv(.winapi) i32;
extern "user32" fn GetMenuItemCount(?*anyopaque) callconv(.winapi) i32;
extern "user32" fn GetMenuStringW(?*anyopaque, u32, [*]u16, i32, u32) callconv(.winapi) i32;
extern "user32" fn ShowWindow(HWND, i32) callconv(.winapi) i32;
extern "user32" fn PostMessageW(HWND, u32, usize, isize) callconv(.winapi) i32;
extern "user32" fn PeekMessageW(*MSG, HWND, u32, u32, u32) callconv(.winapi) i32;
extern "user32" fn DestroyWindow(HWND) callconv(.winapi) i32;
extern "user32" fn IsWindow(HWND) callconv(.winapi) i32;
extern "kernel32" fn Sleep(u32) callconv(.winapi) void;

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const labels = [_][*:0]const u16{ W("1: fee fie"), W("2: huff and puff"), W("3: mirror mirror"), W("4: tick tock"), W("5: Exit") };
    const hwnd = CreateWindowExW(0, W("STATIC"), W("M E N U"), 0x10CF0000, 100, 100, 500, 450, null, null, null, null);
    const bar = CreateMenu();
    const popup = CreatePopupMenu();
    for (labels, 0..) |l, i| _ = AppendMenuW(popup, 0, i + 1, l);
    _ = AppendMenuW(bar, 0x10, @intFromPtr(popup), W("M E N U"));
    _ = SetMenu(hwnd, bar);
    _ = ShowWindow(hwnd, 5);
    try w.print("Window created: M E N U\n", .{});

    try w.print("Menu items: {d}\n", .{GetMenuItemCount(popup)});
    var text: [64]u16 = undefined;
    var out: [128]u8 = undefined;
    for (1..6) |i| {
        const n: usize = @intCast(GetMenuStringW(popup, @intCast(i), &text, 64, 0));
        const len = try std.unicode.utf16LeToUtf8(&out, text[0..n]);
        try w.print("{s}\n", .{out[0..len]});
    }

    // choose item 3 as the user would: the menu sends WM_COMMAND with the item id
    _ = PostMessageW(hwnd, 0x0111, 3, 0);
    var msg: MSG = undefined;
    while (true) {
        if (PeekMessageW(&msg, null, 0, 0, 1) != 0 and msg.message == 0x0111) break;
    }
    const n: usize = @intCast(GetMenuStringW(popup, @intCast(msg.wParam), &text, 64, 0));
    const len = try std.unicode.utf16LeToUtf8(&out, text[0..n]);
    try w.print("Menu item invoked: {d}\n", .{msg.wParam});
    try w.print("You chose : {s}\n", .{out[3..len]});

    Sleep(1000);
    _ = DestroyWindow(hwnd);
    try w.print("{s}\n", .{if (IsWindow(hwnd) != 0) "Window open" else "Window closed"});
    try w.flush();
}
