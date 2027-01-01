// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
const std = @import("std");

fn jumpSearch(a: []const i64, val: i64) ?usize {
    const length = a.len;
    const jump: usize = @intFromFloat(@trunc(@sqrt(@as(f64, @floatFromInt(length)))));
    var left: usize = 0;
    var right: usize = 0;
    while (left < length and a[left] <= val) {
        right = @min(length - 1, left + jump);
        if (a[left] <= val and a[right] >= val) break;
        left += jump;
    }
    if (left >= length or a[left] > val) return null;
    right = @min(length - 1, right);
    var i = left;
    while (i <= right and a[i] <= val) : (i += 1) {
        if (a[i] == val) return i;
    }
    return null;
}

fn show(w: *std.Io.Writer, a: []const i64, val: i64) !void {
    if (jumpSearch(a, val)) |index| {
        try w.print("{d}: index {d}\n", .{ val, index });
    } else {
        try w.print("{d}: not in the list\n", .{val});
    }
}

fn printList(w: *std.Io.Writer, a: []const i64) !void {
    try w.writeAll("[");
    for (a, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const numbers = [_]i64{ 1, 2, 3, 4, 5, 6, 7, 8, 9 };
    try printList(w, &numbers);
    for ([_]i64{ 5, 1, 9, 0, 10 }) |val| try show(w, &numbers, val);

    const primes = [_]i64{ 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
    try printList(w, &primes);
    for ([_]i64{ 2, 3, 13, 29, 31, 1, 12, 40 }) |val| try show(w, &primes, val);
    try w.flush();
}
