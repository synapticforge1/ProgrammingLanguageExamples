// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const windows = std.os.windows;

const Coord = extern struct { x: i16, y: i16 };
const SmallRect = extern struct { left: i16, top: i16, right: i16, bottom: i16 };
const ConsoleScreenBufferInfo = extern struct {
    size: Coord,
    cursor_position: Coord,
    attributes: u16,
    window: SmallRect,
    maximum_window_size: Coord,
};
extern "kernel32" fn GetStdHandle(n: u32) callconv(.winapi) ?*anyopaque;
extern "kernel32" fn GetConsoleScreenBufferInfo(h: ?*anyopaque, info: *ConsoleScreenBufferInfo) callconv(.winapi) i32;

pub fn main(init: std.process.Init) !void {
    var columns: i32 = 80; // fallback when stdout is not a console (D65)
    var rows: i32 = 25;
    var info: ConsoleScreenBufferInfo = undefined;
    const console = GetStdHandle(0xFFFFFFF5); // STD_OUTPUT_HANDLE (-11)
    if (console != null and GetConsoleScreenBufferInfo(console, &info) != 0) {
        columns = @as(i32, info.window.right) - info.window.left + 1;
        rows = @as(i32, info.window.bottom) - info.window.top + 1;
    }
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("({d}, {d})\n", .{ columns, rows });
    try w.flush();
}
