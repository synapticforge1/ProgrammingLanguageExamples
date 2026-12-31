// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Point = struct { x: f64, y: f64 };

fn lineIntersect(ax1: f64, ay1: f64, ax2: f64, ay2: f64, bx1: f64, by1: f64, bx2: f64, by2: f64) ?Point {
    const d = (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1);
    if (d == 0) return null;
    const uA = ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d;
    const uB = ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d;
    if (!(0 <= uA and uA <= 1 and 0 <= uB and uB <= 1)) return null;
    return Point{ .x = ax1 + uA * (ax2 - ax1), .y = ay1 + uA * (ay2 - ay1) };
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    // one decimal (the result is exactly 5.0)
    if (lineIntersect(4, 0, 6, 10, 0, 3, 10, 7)) |pt| {
        try w.print("({d:.1}, {d:.1})\n", .{ pt.x, pt.y });
    } else {
        try w.print("None\n", .{});
    }
    try w.flush();
}
