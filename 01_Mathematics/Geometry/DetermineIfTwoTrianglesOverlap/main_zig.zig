// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Transliterated from main_py.py (Rosetta Code has no Zig solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A triangle is six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.
const std = @import("std");

const Tri = [6]f64;

fn det2D(t: Tri) f64 {
    return t[0] * (t[3] - t[5]) + t[2] * (t[5] - t[1]) + t[4] * (t[1] - t[3]);
}

// Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed, else fail
fn checkTriWinding(t: *Tri, allowReversed: bool) bool {
    if (det2D(t.*) < 0.0) {
        if (!allowReversed) return false;
        const x = t[2];
        const y = t[3];
        t[2] = t[4];
        t[3] = t[5];
        t[4] = x;
        t[5] = y;
    }
    return true;
}

// Points on the boundary are considered as colliding when onBoundary, else they are not
fn chkEdge(t: Tri, eps: f64, onBoundary: bool) bool {
    return if (onBoundary) det2D(t) < eps else det2D(t) <= eps;
}

fn triTri2D(a1: Tri, a2: Tri, eps: f64, allowReversed: bool, onBoundary: bool) bool {
    var t1 = a1;
    var t2 = a2;
    if (!checkTriWinding(&t1, allowReversed) or !checkTriWinding(&t2, allowReversed)) return false;

    // For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
    const pairs = [2][2]Tri{ .{ t1, t2 }, .{ t2, t1 } };
    for (pairs) |pair| {
        const a = pair[0];
        const b = pair[1];
        for (0..3) |i| {
            const j = (i + 1) % 3;
            var all = true;
            for (0..3) |k| {
                const e = Tri{ a[2 * i], a[2 * i + 1], a[2 * j], a[2 * j + 1], b[2 * k], b[2 * k + 1] };
                if (!chkEdge(e, eps, onBoundary)) all = false;
            }
            if (all) return false;
        }
    }
    return true;
}

fn str(b: bool) []const u8 {
    return if (b) "True" else "False";
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 5, 0, 0, 5 }, .{ 0, 0, 5, 0, 0, 6 }, 0.0, false, true)), str(true) });
    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 0, 5, 5, 0 }, .{ 0, 0, 0, 6, 5, 0 }, 0.0, true, true)), str(true) });
    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 5, 0, 0, 5 }, .{ -10, 0, -5, 0, -1, 6 }, 0.0, false, true)), str(false) });
    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 5, 0, 2.5, 5 }, .{ 0, 4, 2.5, -1, 5, 4 }, 0.0, false, true)), str(true) });
    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 1, 1, 0, 2 }, .{ 2, 1, 3, 0, 3, 2 }, 0.0, false, true)), str(false) });
    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 1, 1, 0, 2 }, .{ 2, 1, 3, -2, 3, 4 }, 0.0, false, true)), str(false) });
    // Barely touching
    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 1, 0, 0, 1 }, .{ 1, 0, 2, 0, 1, 1 }, 0.0, false, true)), str(true) });
    try w.print("{s} {s}\n", .{ str(triTri2D(.{ 0, 0, 1, 0, 0, 1 }, .{ 1, 0, 2, 0, 1, 1 }, 0.0, false, false)), str(false) });
    try w.flush();
}
