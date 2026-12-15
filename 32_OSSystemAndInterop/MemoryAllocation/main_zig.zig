// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = init.gpa;

    var ints = try a.alloc(i32, 10);
    var sum: i32 = 0;
    for (ints, 0..) |*x, i| {
        x.* = @intCast(i * i);
        sum += x.*;
    }
    try w.print("heap: 10 ints filled with i*i, sum = {d}\n", .{sum});

    ints = try a.realloc(ints, 11);
    ints[10] = 100;
    sum = 0;
    for (ints) |x| sum += x;
    try w.print("heap: grown to 11 ints, last = {d}, sum = {d}\n", .{ ints[10], sum });

    const zeroed = try a.alloc(i32, 10);
    @memset(zeroed, 0);
    sum = 0;
    for (zeroed) |x| sum += x;
    try w.print("heap: zeroed 10 ints, sum = {d}\n", .{sum});

    var onstack: [10]i32 = undefined;
    sum = 0;
    for (&onstack, 0..) |*x, i| {
        x.* = @intCast(i * 3);
        sum += x.*;
    }
    try w.print("stack: 10 ints filled with i*3, sum = {d}\n", .{sum});

    a.free(ints);
    a.free(zeroed);
    try w.print("released\n", .{});
    try w.flush();
}
