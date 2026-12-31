// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer, ArrayList and allocator API) and the shared output format (main_py.py: "(x, y)" points in one bracketed list). See ATTRIBUTION.md.
const std = @import("std");

const Point = struct {
    x: f32,
    y: f32,
};

fn calculateConvexHull(allocator: std.mem.Allocator, points: []const Point) ![]Point {
    // There must be at least 3 points
    if (points.len < 3) {
        const result = try allocator.alloc(Point, points.len);
        @memcpy(result, points);
        return result;
    }

    var hull: std.ArrayList(Point) = .empty;
    defer hull.deinit(allocator);

    // Find the left most point in the polygon
    var left_most_idx: usize = 0;
    for (points, 0..) |p, i| {
        if (p.x < points[left_most_idx].x) {
            left_most_idx = i;
        }
    }

    var p = left_most_idx;
    var q: usize = 0;

    while (true) {
        // The left most point must be part of the hull
        try hull.append(allocator, points[p]);

        q = (p + 1) % points.len;

        for (points, 0..) |_, i| {
            if (orientation(&points[p], &points[i], &points[q]) == 2) {
                q = i;
            }
        }

        p = q;

        // Break from loop once we reach the first point again
        if (p == left_most_idx) break;
    }

    return hull.toOwnedSlice(allocator);
}

// Calculate orientation for 3 points
// 0 -> Straight line
// 1 -> Clockwise
// 2 -> Counterclockwise
fn orientation(p: *const Point, q: *const Point, r: *const Point) usize {
    const val = (q.y - p.y) * (r.x - q.x) - (q.x - p.x) * (r.y - q.y);

    if (val == 0) return 0;
    if (val > 0) return 1 else return 2;
}

fn pt(x: i32, y: i32) Point {
    return Point{ .x = @as(f32, @floatFromInt(x)), .y = @as(f32, @floatFromInt(y)) };
}

pub fn main(init: std.process.Init) !void {
    const allocator = std.heap.page_allocator;

    const points = [_]Point{
        pt(16, 3),  pt(12, 17), pt(0, 6),  pt(-4, -6), pt(16, 6),
        pt(16, -7), pt(16, -3), pt(17, -4), pt(5, 19),  pt(19, -8),
        pt(3, 16),  pt(12, 13), pt(3, -4),  pt(17, 5),  pt(-3, 15),
        pt(-3, -9), pt(0, 11),  pt(-9, -3), pt(-4, -2), pt(12, 10),
    };

    const hull = try calculateConvexHull(allocator, &points);
    defer allocator.free(hull);

    var buf: [1024]u8 = undefined;
    var w: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    try w.interface.writeAll("Convex Hull: [");
    for (hull, 0..) |point, i| {
        if (i > 0) try w.interface.writeAll(", ");
        try w.interface.print("({d}, {d})", .{ @as(i32, @intFromFloat(point.x)), @as(i32, @intFromFloat(point.y)) });
    }
    try w.interface.writeAll("]\n");
    try w.interface.flush();
}
