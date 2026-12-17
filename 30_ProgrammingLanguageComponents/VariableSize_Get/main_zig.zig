// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("An i32 contains {d} bytes.\n", .{@sizeOf(i32)});
    try w.print("A u8 contains {d} bytes.\n", .{@sizeOf(u8)});
    try w.print("An i64 contains {d} bytes.\n", .{@sizeOf(i64)});
    try w.print("An f32 contains {d} bytes.\n", .{@sizeOf(f32)});
    try w.print("An f64 contains {d} bytes.\n", .{@sizeOf(f64)});
    try w.print("A usize contains {d} bytes.\n", .{@sizeOf(usize)});
    try w.print("A slice []const u8 contains {d} bytes.\n", .{@sizeOf([]const u8)});
    const a: i32 = 1;
    try w.print("The variable a occupies {d} bytes.\n", .{@sizeOf(@TypeOf(a))});
    const arr: [13]i32 = undefined;
    try w.print("An [13]i32 array occupies {d} bytes.\n", .{@sizeOf(@TypeOf(arr))});
    try w.flush();
}
