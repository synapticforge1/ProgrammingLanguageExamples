// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Writer = std.Io.Writer;

fn centroid(pts: []const []const f64, ctr: []f64) void {
    const n: f64 = @floatFromInt(pts.len);
    for (ctr, 0..) |*c, j| {
        c.* = 0.0;
        for (pts) |p| c.* += p[j];
        c.* /= n;
    }
}

// {d} prints the shortest round-trip digits; ".0" is added to a whole number, like Python's repr
fn fmt(w: *Writer, x: f64) !void {
    var buf: [64]u8 = undefined;
    const s = try std.fmt.bufPrint(&buf, "{d}", .{x});
    try w.writeAll(s);
    if (std.mem.indexOfScalar(u8, s, '.') == null) try w.writeAll(".0");
}

fn braces(w: *Writer, v: []const f64) !void {
    try w.writeAll("{");
    for (v, 0..) |x, i| {
        if (i > 0) try w.writeAll(", ");
        try fmt(w, x);
    }
    try w.writeAll("}");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const s1 = [_][]const f64{ &.{1.0}, &.{2.0}, &.{3.0} };
    const s2 = [_][]const f64{ &.{ 8.0, 2.0 }, &.{ 0.0, 0.0 } };
    const s3 = [_][]const f64{ &.{ 5.0, 5.0, 0.0 }, &.{ 10.0, 10.0, 0.0 } };
    const s4 = [_][]const f64{ &.{ 1.0, 3.1, 6.5 }, &.{ -2.0, -5.0, 3.4 }, &.{ -7.0, -4.0, 9.0 }, &.{ 2.0, 0.0, 3.0 } };
    const s5 = [_][]const f64{ &.{ 0.0, 0.0, 0.0, 0.0, 1.0 }, &.{ 0.0, 0.0, 0.0, 1.0, 0.0 }, &.{ 0.0, 0.0, 1.0, 0.0, 0.0 }, &.{ 0.0, 1.0, 0.0, 0.0, 0.0 } };
    const sets = [_][]const []const f64{ &s1, &s2, &s3, &s4, &s5 };

    for (sets) |pts| {
        var ctr: [5]f64 = undefined;
        const c = ctr[0..pts[0].len];
        centroid(pts, c);
        try w.writeAll("{");
        for (pts, 0..) |p, i| {
            if (i > 0) try w.writeAll(", ");
            try braces(w, p);
        }
        try w.writeAll("} => Centroid: ");
        try braces(w, c);
        try w.writeAll("\n");
    }
    try w.flush();
}
