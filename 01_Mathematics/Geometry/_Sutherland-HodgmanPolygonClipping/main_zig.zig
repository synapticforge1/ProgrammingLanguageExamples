// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 and the shared output: fixed-size point lists replace ArrayList and the allocator, vertices print rounded to 14 significant digits (D74), and plot.svg is written (D16). See ATTRIBUTION.md.
const std = @import("std");

const Point = struct {
    x: f64,
    y: f64,
};

// a point list with room for 32 vertices
const Polygon = struct {
    points: [32]Point = undefined,
    len: usize = 0,

    fn append(self: *Polygon, p: Point) void {
        self.points[self.len] = p;
        self.len += 1;
    }
};

fn isInside(p: Point, cp1: Point, cp2: Point) bool {
    return (cp2.x - cp1.x) * (p.y - cp1.y) > (cp2.y - cp1.y) * (p.x - cp1.x);
}

fn computeIntersection(cp1: Point, cp2: Point, s: Point, e: Point) Point {
    const dc = Point{
        .x = cp1.x - cp2.x,
        .y = cp1.y - cp2.y,
    };
    const dp = Point{
        .x = s.x - e.x,
        .y = s.y - e.y,
    };
    const n1 = cp1.x * cp2.y - cp1.y * cp2.x;
    const n2 = s.x * e.y - s.y * e.x;
    const n3 = 1.0 / (dc.x * dp.y - dc.y * dp.x);

    return Point{
        .x = (n1 * dp.x - n2 * dc.x) * n3,
        .y = (n1 * dp.y - n2 * dc.y) * n3,
    };
}

fn sutherlandHodgmanClip(subject_polygon: Polygon, clip_polygon: Polygon) Polygon {
    var result_ring = subject_polygon;

    if (clip_polygon.len == 0) {
        return result_ring;
    }

    var cp1 = clip_polygon.points[clip_polygon.len - 1];

    for (clip_polygon.points[0..clip_polygon.len]) |cp2| {
        const input = result_ring;
        result_ring.len = 0;

        if (input.len == 0) {
            continue;
        }

        var s = input.points[input.len - 1];

        for (input.points[0..input.len]) |e| {
            if (isInside(e, cp1, cp2)) {
                if (!isInside(s, cp1, cp2)) {
                    result_ring.append(computeIntersection(cp1, cp2, s, e));
                }
                result_ring.append(e);
            } else if (isInside(s, cp1, cp2)) {
                result_ring.append(computeIntersection(cp1, cp2, s, e));
            }
            s = e;
        }

        cp1 = cp2;
    }

    return result_ring;
}

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    const neg = x < 0;
    const a = @abs(x);
    var s: f64 = 1.0;
    while (a * s < 1.0e13) s *= 10.0;
    while (a * s >= 1.0e14) s /= 10.0;
    const v = a * s;
    var n = @floor(v);
    const d = v - n;
    if (d > 0.5 or (d == 0.5 and @mod(n, 2.0) == 1.0)) n += 1.0;
    const out = n / s;
    return if (neg) -out else out;
}

// the shortest form of the rounded value, with ".0" on a whole number (Python's repr)
fn fmt(x: f64, buf: []u8) []const u8 {
    const s = std.fmt.bufPrint(buf, "{d}", .{r14(x)}) catch unreachable;
    if (std.mem.indexOfScalar(u8, s, '.') == null) {
        buf[s.len] = '.';
        buf[s.len + 1] = '0';
        return buf[0 .. s.len + 2];
    }
    return s;
}

// hundredths as an integer, so every language writes the same text: 116.67
fn svgPath(w: *std.Io.Writer, poly: Polygon) !void {
    for (poly.points[0..poly.len], 0..) |p, i| {
        const x: u64 = @intFromFloat(@floor(p.x * 100 + 0.5));
        const y: u64 = @intFromFloat(@floor(p.y * 100 + 0.5));
        try w.print("{s} {d}.{d:0>2} {d}.{d:0>2} ", .{ if (i == 0) "M" else "L", x / 100, x % 100, y / 100, y % 100 });
    }
    try w.writeAll("Z");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var subject_polygon = Polygon{};
    const sp = [_]Point{ .{ .x = 50, .y = 150 }, .{ .x = 200, .y = 50 }, .{ .x = 350, .y = 150 }, .{ .x = 350, .y = 300 }, .{ .x = 250, .y = 300 }, .{ .x = 200, .y = 250 }, .{ .x = 150, .y = 350 }, .{ .x = 100, .y = 250 }, .{ .x = 100, .y = 200 } };
    for (sp) |p| subject_polygon.append(p);

    var clip_polygon = Polygon{};
    const cp = [_]Point{ .{ .x = 100, .y = 100 }, .{ .x = 300, .y = 100 }, .{ .x = 300, .y = 300 }, .{ .x = 100, .y = 300 } };
    for (cp) |p| clip_polygon.append(p);

    const result = sutherlandHodgmanClip(subject_polygon, clip_polygon);

    var b1: [64]u8 = undefined;
    var b2: [64]u8 = undefined;
    try w.writeAll("Clipped polygon:\n");
    for (result.points[0..result.len]) |p| {
        try w.print("({s}, {s})\n", .{ fmt(p.x, &b1), fmt(p.y, &b2) });
    }

    var svg_buf: [4096]u8 = undefined;
    var sw = std.Io.Writer.fixed(&svg_buf);
    try sw.writeAll("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n<rect width=\"400\" height=\"400\" fill=\"white\"/>\n<path d=\"");
    try svgPath(&sw, subject_polygon);
    try sw.writeAll("\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n<path d=\"");
    try svgPath(&sw, clip_polygon);
    try sw.writeAll("\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n<path d=\"");
    try svgPath(&sw, result);
    try sw.writeAll("\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n</svg>\n");
    try std.Io.Dir.cwd().writeFile(init.io, .{ .sub_path = "plot.svg", .data = sw.buffered() });
    try w.writeAll("Wrote plot.svg\n");
    try w.flush();
}
