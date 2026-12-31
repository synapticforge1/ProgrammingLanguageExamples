// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Point = struct { x: f64, y: f64 };

fn perpendicularDistance(p: Point, a: Point, b: Point) f64 {
    const dx = b.x - a.x;
    const dy = b.y - a.y;
    const mag = @sqrt(dx * dx + dy * dy);
    if (mag > 0) {
        return @abs((p.y - a.y) * dx - (p.x - a.x) * dy) / mag;
    }
    return 0.0;
}

// Appends the indices kept between start and end (both included) to out.
fn simplifyDp(coords: []const Point, start: usize, end: usize, tolerance: f64, out: *std.ArrayList(usize), gpa: std.mem.Allocator) !void {
    var max_distance: f64 = 0.0;
    var index: usize = 0;
    var i = start + 1;
    while (i < end) : (i += 1) {
        const d = perpendicularDistance(coords[i], coords[start], coords[end]);
        if (d > max_distance) {
            max_distance = d;
            index = i;
        }
    }
    if (max_distance > tolerance) {
        try simplifyDp(coords, start, index, tolerance, out, gpa);
        _ = out.pop(); // drop the duplicate middle point
        try simplifyDp(coords, index, end, tolerance, out, gpa);
    } else {
        try out.append(gpa, start);
        try out.append(gpa, end);
    }
}

// Whole numbers print without ".0", like main_py.py's json.dumps; -0.1 prints as -0.1.
fn writeNum(w: *std.Io.Writer, v: f64) !void {
    if (v == @trunc(v)) {
        try w.print("{d}", .{@as(i64, @intFromFloat(v))});
    } else {
        try w.print("{d}", .{v});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const coords = [_]Point{
        .{ .x = 0, .y = 0 },   .{ .x = 1, .y = 0.1 }, .{ .x = 2, .y = -0.1 }, .{ .x = 3, .y = 5 },
        .{ .x = 4, .y = 6 },   .{ .x = 5, .y = 7 },   .{ .x = 6, .y = 8.1 },  .{ .x = 7, .y = 9 },
        .{ .x = 8, .y = 9 },   .{ .x = 9, .y = 9 },
    };
    var kept: std.ArrayList(usize) = .empty;
    defer kept.deinit(gpa);
    try simplifyDp(&coords, 0, coords.len - 1, 1.0, &kept, gpa);

    try w.writeAll("LineString [");
    for (kept.items, 0..) |idx, n| {
        if (n > 0) try w.writeAll(", ");
        try w.writeAll("[");
        try writeNum(w, coords[idx].x);
        try w.writeAll(", ");
        try writeNum(w, coords[idx].y);
        try w.writeAll("]");
    }
    try w.writeAll("]\n");
    try w.flush();
}
