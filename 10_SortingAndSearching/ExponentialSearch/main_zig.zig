// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
const std = @import("std");

fn binarySearch(lys: []const i64, val: i64) ?usize {
    var first: i64 = 0;
    var last: i64 = @as(i64, @intCast(lys.len)) - 1;
    var index: ?usize = null;
    while (first <= last and index == null) {
        const mid = @divFloor(first + last, 2);
        const item = lys[@intCast(mid)];
        if (item == val) {
            index = @intCast(mid);
        } else if (val < item) {
            last = mid - 1;
        } else {
            first = mid + 1;
        }
    }
    return index;
}

fn exponentialSearch(lys: []const i64, val: i64) ?usize {
    if (lys[0] == val) return 0;
    var index: usize = 1;
    while (index < lys.len and lys[index] <= val) index *= 2;
    return binarySearch(lys[0..@min(index, lys.len)], val);
}

fn show(w: *std.Io.Writer, lys: []const i64, val: i64) !void {
    if (exponentialSearch(lys, val)) |index| {
        try w.print("{d}: index {d}\n", .{ val, index });
    } else {
        try w.print("{d}: not in the list\n", .{val});
    }
}

fn printList(w: *std.Io.Writer, lys: []const i64) !void {
    try w.writeAll("[");
    for (lys, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const numbers = [_]i64{ 1, 2, 3, 4, 5, 6, 7, 8 };
    try printList(w, &numbers);
    for ([_]i64{ 3, 1, 8, 0, 9 }) |val| try show(w, &numbers, val);

    const primes = [_]i64{ 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
    try printList(w, &primes);
    for ([_]i64{ 2, 3, 13, 29, 31, 1, 12, 40 }) |val| try show(w, &primes, val);
    try w.flush();
}
