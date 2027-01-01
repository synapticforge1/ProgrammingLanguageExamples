// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
const std = @import("std");

fn interpolationSearch(a: []const i64, val: i64) ?usize {
    // high is signed: it is -1 for an empty list
    var low: i64 = 0;
    var high: i64 = @as(i64, @intCast(a.len)) - 1;
    while (low <= high and val >= a[@intCast(low)] and val <= a[@intCast(high)]) {
        const bottom = a[@intCast(low)];
        const top = a[@intCast(high)];
        if (bottom == top) return @intCast(low); // val lies between two equal numbers, so it is that number
        const width: f64 = @floatFromInt(high - low);
        const range: f64 = @floatFromInt(top - bottom);
        const distance: f64 = @floatFromInt(val - bottom);
        const index = low + @as(i64, @intFromFloat(@trunc(width / range * distance)));
        const found = a[@intCast(index)];
        if (found == val) return @intCast(index);
        if (found < val) {
            low = index + 1;
        } else {
            high = index - 1;
        }
    }
    return null;
}

fn show(w: *std.Io.Writer, a: []const i64, val: i64) !void {
    if (interpolationSearch(a, val)) |index| {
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

    const numbers = [_]i64{ 1, 2, 3, 4, 5, 6, 7, 8 };
    try printList(w, &numbers);
    for ([_]i64{ 6, 1, 8, 0, 9 }) |val| try show(w, &numbers, val);

    const primes = [_]i64{ 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
    try printList(w, &primes);
    for ([_]i64{ 2, 3, 13, 29, 31, 1, 12, 40 }) |val| try show(w, &primes, val);

    const single = [_]i64{4};
    try printList(w, &single);
    try show(w, &single, 4);
    try w.flush();
}
