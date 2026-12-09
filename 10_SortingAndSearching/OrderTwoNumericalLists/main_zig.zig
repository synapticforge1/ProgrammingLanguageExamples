// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn cmp(a: []const i32, b: []const i32) i32 {
    const n = @min(a.len, b.len);
    for (0..n) |i| {
        if (a[i] != b[i]) return if (a[i] > b[i]) 1 else -1;
    }
    if (a.len == b.len) return 0;
    return if (a.len > b.len) 1 else -1;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const lists = [_][]const i32{
        &.{ 1, 2, 3, 4, 5 },
        &.{ 1, 2, 1, 5, 2, 2 },
        &.{ 1, 2, 1, 5, 2 },
        &.{ 1, 2, 1, 5, 2 },
        &.{ 1, 2, 1, 3, 2 },
        &.{ 1, 2, 0, 4, 4, 0, 0, 0 },
        &.{ 1, 2, 0, 4, 4, 1, 0, 0 },
    };
    for (lists, 0..) |l, i| {
        try w.print("list{d} : [", .{i + 1});
        for (l, 0..) |v, j| try w.print("{s}{d}", .{ if (j == 0) "" else ", ", v });
        try w.print("]\n", .{});
    }
    try w.print("\n", .{});
    for (0..lists.len - 1) |i| {
        const gt = cmp(lists[i], lists[i + 1]) > 0;
        try w.print("list{d} > list{d} = {s}\n", .{ i + 1, i + 2, if (gt) "True" else "False" });
    }
    try w.flush();
}
