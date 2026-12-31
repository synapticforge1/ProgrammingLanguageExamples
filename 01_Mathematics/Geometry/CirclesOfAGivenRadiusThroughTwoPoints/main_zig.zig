// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    if (x == 0.0) return 0.0;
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

const Pt = struct { x: f64, y: f64 };
const Circle = struct { x: f64, y: f64, r: f64 };
const Result = union(enum) { circles: [2]Circle, err: []const u8 };

fn circlesFromP1P2R(p1: Pt, p2: Pt, r: f64) Result {
    if (r == 0.0) return .{ .err = "radius of zero" };
    if (p1.x == p2.x and p1.y == p2.y) return .{ .err = "coincident points gives infinite number of Circles" };
    // delta x, delta y between points
    const dx = p2.x - p1.x;
    const dy = p2.y - p1.y;
    // dist between points
    const q = @sqrt(dx * dx + dy * dy);
    if (q > 2.0 * r) return .{ .err = "separation of points > diameter" };
    // halfway point
    const x3 = (p1.x + p2.x) / 2;
    const y3 = (p1.y + p2.y) / 2;
    // distance along the mirror line
    const d = @sqrt(r * r - (q / 2) * (q / 2));
    return .{ .circles = .{
        .{ .x = x3 - d * dy / q, .y = y3 + d * dx / q, .r = @abs(r) },
        .{ .x = x3 + d * dy / q, .y = y3 - d * dx / q, .r = @abs(r) },
    } };
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var b: [5][64]u8 = undefined;

    const Case = struct { p1: Pt, p2: Pt, r: f64 };
    const cases = [_]Case{
        .{ .p1 = .{ .x = 0.1234, .y = 0.9876 }, .p2 = .{ .x = 0.8765, .y = 0.2345 }, .r = 2.0 },
        .{ .p1 = .{ .x = 0.0000, .y = 2.0000 }, .p2 = .{ .x = 0.0000, .y = 0.0000 }, .r = 1.0 },
        .{ .p1 = .{ .x = 0.1234, .y = 0.9876 }, .p2 = .{ .x = 0.1234, .y = 0.9876 }, .r = 2.0 },
        .{ .p1 = .{ .x = 0.1234, .y = 0.9876 }, .p2 = .{ .x = 0.8765, .y = 0.2345 }, .r = 0.5 },
        .{ .p1 = .{ .x = 0.1234, .y = 0.9876 }, .p2 = .{ .x = 0.1234, .y = 0.9876 }, .r = 0.0 },
    };
    for (cases) |c| {
        try w.print("Through points:\n  Pt(x={s}, y={s}),\n  Pt(x={s}, y={s})\n  and radius {d:.6}\nYou can construct the following circles:\n", .{
            fmt(c.p1.x, &b[0]), fmt(c.p1.y, &b[1]), fmt(c.p2.x, &b[2]), fmt(c.p2.y, &b[3]), c.r,
        });
        switch (circlesFromP1P2R(c.p1, c.p2, c.r)) {
            .circles => |cs| {
                for (cs) |k| {
                    try w.print("  Circle(x={s}, y={s}, r={s})\n", .{ fmt(k.x, &b[0]), fmt(k.y, &b[1]), fmt(k.r, &b[2]) });
                }
                try w.writeAll("\n");
            },
            .err => |msg| try w.print("  ERROR: {s}\n\n", .{msg}),
        }
    }
    try w.flush();
}
