// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const ESC = "\x1b";
const MAXX = 80; // fallback screen size (D65)
const MAXY = 24;

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll(ESC ++ "[2J"); // clear the screen first
    try w.writeAll(ESC ++ "[10;10H"); // an initial position
    try w.writeAll(ESC ++ "[1D"); // left
    try w.writeAll(ESC ++ "[1C"); // right
    try w.writeAll(ESC ++ "[1A"); // up
    try w.writeAll(ESC ++ "[1B"); // down
    try w.writeAll(ESC ++ "[1G"); // beginning of line
    try w.print(ESC ++ "[{d}G", .{MAXX}); // end of line
    try w.writeAll(ESC ++ "[H"); // top left
    try w.print(ESC ++ "[{d};{d}H", .{ MAXY, MAXX }); // bottom right
    try w.writeAll("\n");
    try w.flush();
}
