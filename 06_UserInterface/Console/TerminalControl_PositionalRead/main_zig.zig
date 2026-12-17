// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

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
extern "kernel32" fn ReadConsoleOutputCharacterW(h: ?*anyopaque, buf: *u16, len: u32, pos: Coord, read: *u32) callconv(.winapi) i32;

pub fn main(init: std.process.Init) !void {
    const grid = [10][]const u8{
        "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF",
    };
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    for (grid) |line| try w.print("{s}\n", .{line});
    try w.flush();

    var c: u16 = grid[5][2]; // the program's own copy (D65 fallback)

    // On a real console, read the character back from the screen instead.
    const console = GetStdHandle(0xFFFFFFF5); // STD_OUTPUT_HANDLE (-11)
    var info: ConsoleScreenBufferInfo = undefined;
    if (console != null and GetConsoleScreenBufferInfo(console, &info) != 0) {
        const pos = Coord{ .x = 2, .y = info.cursor_position.y - 10 + 5 }; // column 3, row 6 of the grid
        var ch: u16 = 0;
        var len: u32 = 0;
        if (ReadConsoleOutputCharacterW(console, &ch, 1, pos, &len) != 0 and len > 0) c = ch;
    }

    try w.print("Character at column 3, row 6 = {c}\n", .{@as(u8, @truncate(c))});
    try w.flush();
}
