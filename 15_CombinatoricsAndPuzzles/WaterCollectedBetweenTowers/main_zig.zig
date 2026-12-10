// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn printList(w: *std.Io.Writer, label: []const u8, a: []const i32) !void {
    try w.print("{s}[", .{label});
    for (a, 0..) |v, i| {
        if (i > 0) try w.print(", ", .{});
        try w.print("{d}", .{v});
    }
    try w.print("]\n", .{});
}

fn waterCollected(w: *std.Io.Writer, tower: []const i32) !i32 {
    const n = tower.len;
    var highest_left: [16]i32 = undefined;
    var highest_right: [16]i32 = undefined;
    var water_level: [16]i32 = undefined;
    var total: i32 = 0;
    for (0..n) |i| {
        highest_left[i] = if (i == 0) 0 else @max(highest_left[i - 1], tower[i - 1]);
    }
    var j: usize = n;
    while (j > 0) {
        j -= 1;
        highest_right[j] = if (j + 1 == n) 0 else @max(highest_right[j + 1], tower[j + 1]);
    }
    for (0..n) |i| {
        water_level[i] = @max(@min(highest_left[i], highest_right[i]) - tower[i], 0);
        total += water_level[i];
    }
    try printList(w, "highest_left:   ", highest_left[0..n]);
    try printList(w, "highest_right:  ", highest_right[0..n]);
    try printList(w, "water_level:    ", water_level[0..n]);
    try printList(w, "tower_level:    ", tower);
    try w.print("total_water:    {d}\n\n", .{total});
    return total;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const towers = [_][]const i32{
        &.{ 1, 5, 3, 7, 2 },
        &.{ 5, 3, 7, 2, 6, 4, 5, 9, 1, 2 },
        &.{ 2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1 },
        &.{ 5, 5, 5, 5 },
        &.{ 5, 6, 7, 8 },
        &.{ 8, 7, 7, 6 },
        &.{ 6, 7, 10, 7, 6 },
    };
    for (towers) |t| {
        _ = try waterCollected(w, t);
    }
    try w.flush();
}
