// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (new std.Io writer, no ArrayList.init/format). See ATTRIBUTION.md.
// Output follows main_py.py (the standard, D5). Changed from the RC code: fixed-size arrays of 5 vertices replace ArrayList (the polygons all have five), and the printing.
const std = @import("std");

pub const Point = struct {
    x: f32,
    y: f32,

    pub fn init(x: f32, y: f32) Point {
        return .{ .x = x, .y = y };
    }
};

pub const Vector = struct {
    x: f32,
    y: f32,

    pub fn scalarProduct(self: *const Vector, other: *const Vector) f32 {
        return self.x * other.x + self.y * other.y;
    }

    pub fn edgeWith(self: *const Vector, other: *const Vector) Vector {
        return .{
            .x = self.x - other.x,
            .y = self.y - other.y,
        };
    }

    pub fn perpendicular(self: *const Vector) Vector {
        return .{
            .x = -self.y,
            .y = self.x,
        };
    }
};

pub const Projection = struct {
    min: f32,
    max: f32,

    pub fn overlaps(self: *const Projection, other: *const Projection) bool {
        return !(self.max < other.min or other.max < self.min);
    }
};

const n_vertices = 5;

pub const Polygon = struct {
    vertices: [n_vertices]Vector,
    axes: [n_vertices]Vector,

    pub fn init(points: *const [n_vertices]Point) Polygon {
        var vertices: [n_vertices]Vector = undefined;
        for (points, 0..) |p, i| {
            vertices[i] = .{ .x = p.x, .y = p.y };
        }
        var axes: [n_vertices]Vector = undefined;
        for (vertices, 0..) |p1, i| {
            // Use modulo for wrap-around indexing
            const p2 = vertices[(i + 1) % n_vertices];
            const edge = p1.edgeWith(&p2);
            axes[i] = edge.perpendicular();
        }
        return .{ .vertices = vertices, .axes = axes };
    }

    pub fn overlaps(self: *const Polygon, other: *const Polygon) bool {
        // Check axes from this polygon
        for (&self.axes) |*axis| {
            const projection1 = self.projectionOnAxis(axis);
            const projection2 = other.projectionOnAxis(axis);

            if (!projection1.overlaps(&projection2)) {
                return false; // Found a separating axis
            }
        }

        // Check axes from the other polygon
        for (&other.axes) |*axis| {
            const projection1 = self.projectionOnAxis(axis);
            const projection2 = other.projectionOnAxis(axis);

            if (!projection1.overlaps(&projection2)) {
                return false; // Found a separating axis
            }
        }

        return true; // No separating axis found, polygons overlap
    }

    pub fn projectionOnAxis(self: *const Polygon, axis: *const Vector) Projection {
        var min = std.math.inf(f32);
        var max = -std.math.inf(f32);

        for (&self.vertices) |*vertex| {
            const p = axis.scalarProduct(vertex);
            min = @min(min, p);
            max = @max(max, p);
        }

        return .{ .min = min, .max = max };
    }

    pub fn write(self: *const Polygon, w: *std.Io.Writer) !void {
        try w.writeAll("{");
        for (&self.vertices, 0..) |*vertex, i| {
            if (i > 0) try w.writeAll(", ");
            try w.print("{{{d}, {d}}}", .{ @as(i64, @intFromFloat(vertex.x)), @as(i64, @intFromFloat(vertex.y)) });
        }
        try w.writeAll("}");
    }
};

fn report(w: *std.Io.Writer, n1: []const u8, p1: *const Polygon, n2: []const u8, p2: *const Polygon) !void {
    try w.print("{s} = ", .{n1});
    try p1.write(w);
    try w.print(", \n{s} = ", .{n2});
    try p2.write(w);
    try w.print(" \n=> {s} and {s} overlap? {s}\n\n", .{ n1, n2, if (p1.overlaps(p2)) "True" else "False" });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const points1 = [_]Point{
        Point.init(0.0, 0.0), Point.init(0.0, 2.0), Point.init(1.0, 4.0),
        Point.init(2.0, 2.0), Point.init(2.0, 0.0),
    };

    const points2 = [_]Point{
        Point.init(4.0, 0.0), Point.init(4.0, 2.0), Point.init(5.0, 4.0),
        Point.init(6.0, 2.0), Point.init(6.0, 0.0),
    };

    const points3 = [_]Point{
        Point.init(1.0, 0.0), Point.init(1.0, 2.0), Point.init(5.0, 4.0),
        Point.init(9.0, 2.0), Point.init(9.0, 0.0),
    };

    const polygon1 = Polygon.init(&points1);
    const polygon2 = Polygon.init(&points2);
    const polygon3 = Polygon.init(&points3);

    try report(w, "poly1", &polygon1, "poly2", &polygon2);
    try report(w, "poly1", &polygon1, "poly3", &polygon3);
    try report(w, "poly2", &polygon2, "poly3", &polygon3);
    try w.flush();
}
