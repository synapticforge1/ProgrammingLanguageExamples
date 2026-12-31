// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Vector2 = struct { x: f64, y: f64 };
const Projection = struct { min: f64, max: f64 };
const Rectangle = struct { x: f64, y: f64, w: f64, h: f64 };

fn dot(v1: Vector2, v2: Vector2) f64 {
    return v1.x * v2.x + v1.y * v2.y;
}

// A polygon is a slice of [x, y] vertices; the axis of each edge is the edge turned a quarter turn.
fn getAxes(poly: []const [2]f64, axes: []Vector2) void {
    for (poly, 0..) |v1, i| {
        const j = if (i + 1 == poly.len) 0 else i + 1;
        const v2 = poly[j];
        axes[i] = .{ .x = -(v1[1] - v2[1]), .y = v1[0] - v2[0] };
    }
}

fn projectOntoAxis(poly: []const [2]f64, axis: Vector2) Projection {
    var min = dot(axis, .{ .x = poly[0][0], .y = poly[0][1] });
    var max = min;
    for (poly[1..]) |v| {
        const p = dot(axis, .{ .x = v[0], .y = v[1] });
        if (p < min) {
            min = p;
        } else if (p > max) {
            max = p;
        }
    }
    return .{ .min = min, .max = max };
}

fn projectionsOverlap(p1: Projection, p2: Projection) bool {
    return !(p1.max < p2.min or p2.max < p1.min);
}

fn rectToPolygon(r: Rectangle) [4][2]f64 {
    return .{
        .{ r.x, r.y },
        .{ r.x, r.y + r.h },
        .{ r.x + r.w, r.y + r.h },
        .{ r.x + r.w, r.y },
    };
}

fn polygonOverlapsRect(poly1: []const [2]f64, rect: Rectangle) bool {
    const poly2 = rectToPolygon(rect);
    var axes1: [16]Vector2 = undefined;
    var axes2: [4]Vector2 = undefined;
    getAxes(poly1, axes1[0..poly1.len]);
    getAxes(&poly2, &axes2);
    for (axes1[0..poly1.len]) |axis| {
        if (!projectionsOverlap(projectOntoAxis(poly1, axis), projectOntoAxis(&poly2, axis))) return false;
    }
    for (axes2) |axis| {
        if (!projectionsOverlap(projectOntoAxis(poly1, axis), projectOntoAxis(&poly2, axis))) return false;
    }
    return true;
}

// all coordinates here are whole numbers, printed as integers
fn writePoly(w: *std.Io.Writer, poly: []const [2]f64) !void {
    try w.writeAll("{ ");
    for (poly, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{{{d}, {d}}}", .{ @as(i64, @intFromFloat(v[0])), @as(i64, @intFromFloat(v[1])) });
    }
    try w.writeAll(" }");
}

fn pyBool(b: bool) []const u8 {
    return if (b) "True" else "False";
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const poly = [_][2]f64{ .{ 0, 0 }, .{ 0, 2 }, .{ 1, 4 }, .{ 2, 2 }, .{ 2, 0 } };
    const rects = [_]Rectangle{ .{ .x = 4, .y = 0, .w = 2, .h = 2 }, .{ .x = 1, .y = 0, .w = 8, .h = 2 } };
    for (rects, 1..) |rect, n| {
        const pr = rectToPolygon(rect);
        try w.writeAll("poly = ");
        try writePoly(w, &poly);
        try w.print(",   rect{d} = ", .{n});
        try writePoly(w, &pr);
        try w.print("   =>   poly and rect{d} overlap? {s}\n", .{ n, pyBool(polygonOverlapsRect(&poly, rect)) });
    }
    try w.flush();
}
