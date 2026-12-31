// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
const std = @import("std");

const Spline = struct { c0: f64, c1: f64, c2: f64 };
const Curve = struct { x: Spline, y: Spline };

fn bernsteinToSpower(b0: f64, b1: f64, b2: f64) Spline {
    return .{ .c0 = b0, .c1 = (2 * b1) - b0 - b2, .c2 = b2 };
}

fn splinePortion(s: Spline, t0: f64, t1: f64) Spline {
    const t0t0 = t0 * t0;
    const t0t1 = t0 * t1;
    const t1t1 = t1 * t1;
    const c2p1m0 = s.c2 + s.c1 - s.c0;
    return .{
        .c0 = s.c0 + (c2p1m0 * t0) - (s.c1 * t0t0),
        .c1 = (s.c1 * t1t1) - (2 * s.c1 * t0t1) + (s.c1 * t0t0),
        .c2 = s.c0 + (c2p1m0 * t1) - (s.c1 * t1t1),
    };
}

fn curvePortion(c: Curve, t0: f64, t1: f64) Curve {
    return .{ .x = splinePortion(c.x, t0, t1), .y = splinePortion(c.y, t0, t1) };
}

fn flatEnough(c: Curve, tol: f64) bool {
    const dx = c.x.c2 - c.x.c0;
    const dy = c.y.c2 - c.y.c0;
    const errorSquared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1));
    const lengthSquared = (dx * dx) + (dy * dy);
    return errorSquared <= lengthSquared * tol * tol;
}

const Hit = struct { x: f64, y: f64 };

fn testLineSegmentIntersection(ax0: f64, ax1: f64, ay0: f64, ay1: f64, bx0: f64, bx1: f64, by0: f64, by1: f64) ?Hit {
    const anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0);
    const bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
    const denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0));
    const ta = anumer / denom;
    const tb = bnumer / denom;
    if (0 <= ta and ta <= 1 and 0 <= tb and tb <= 1) {
        return .{ .x = ((1 - ta) * ax0) + (ta * ax1), .y = ((1 - ta) * ay0) + (ta * ay1) };
    }
    return null;
}

const Found = struct {
    pts: [10]Hit = undefined,
    n: usize = 0,
};

fn tooClose(x: f64, y: f64, f: *const Found, spacing: f64) bool {
    for (f.pts[0..f.n]) |p| {
        if (@abs(x - p.x) < spacing and @abs(y - p.y) < spacing) return true;
    }
    return false;
}

fn recursion(tp0: f64, tp1: f64, tq0: f64, tq1: f64, P: Curve, Q: Curve, tol: f64, spacing: f64, f: *Found) void {
    if (f.n == f.pts.len) return;
    if (!flatEnough(curvePortion(P, tp0, tp1), tol)) {
        const tpHalf = (0.5 * tp0) + (0.5 * tp1);
        if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
            const tqHalf = (0.5 * tq0) + (0.5 * tq1);
            recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, f);
            recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, f);
            recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, f);
            recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, f);
        } else {
            recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, f);
            recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, f);
        }
    } else if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
        const tqHalf = (0.5 * tq0) + (0.5 * tq1);
        recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, f);
        recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, f);
    } else {
        const p1 = curvePortion(P, tp0, tp1);
        const q1 = curvePortion(Q, tq0, tq1);
        if (testLineSegmentIntersection(p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2, q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2)) |h| {
            if (!tooClose(h.x, h.y, f, spacing)) {
                f.pts[f.n] = h;
                f.n += 1;
            }
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const P = Curve{ .x = bernsteinToSpower(-1, 0, 1), .y = bernsteinToSpower(0, 10, 0) };
    const Q = Curve{ .x = bernsteinToSpower(2, -8, 2), .y = bernsteinToSpower(1, 2, 3) };
    const flatnessTolerance = 0.001;
    const pointSpacing = 0.000001; // max norm minimum spacing
    var found = Found{};
    recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, &found);
    for (found.pts[0..found.n]) |p| {
        try w.print("({d:.6}, {d:.6})\n", .{ p.x, p.y });
    }
    try w.flush();
}
