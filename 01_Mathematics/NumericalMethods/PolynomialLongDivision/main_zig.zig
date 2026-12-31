// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// drops the zero coefficients at the end of the slice and returns the degree
fn degree(poly: *[]f64) isize {
    while (poly.len > 0 and poly.*[poly.len - 1] == 0) poly.len -= 1; // normalize
    return @as(isize, @intCast(poly.len)) - 1;
}

const Result = struct { q: []f64, r: []f64 };

fn polyDiv(gpa: std.mem.Allocator, n: []const f64, divisor: []const f64) !Result {
    var N = try gpa.dupe(f64, n);
    var D = try gpa.dupe(f64, divisor);
    const dD = degree(&D);
    var dN = degree(&N);
    if (dD < 0) return error.DivisionByZero;
    if (dN < dD) {
        const zero = try gpa.alloc(f64, 1);
        zero[0] = 0;
        return .{ .q = zero, .r = N };
    }
    const q = try gpa.alloc(f64, @intCast(dN));
    @memset(q, 0);
    while (dN >= dD) {
        const shift: usize = @intCast(dN - dD);
        const d = try gpa.alloc(f64, shift + D.len);
        @memset(d[0..shift], 0);
        @memcpy(d[shift..], D);
        const mult = N[N.len - 1] / d[d.len - 1];
        q[shift] = mult;
        for (d) |*coeff| coeff.* *= mult;
        for (N, d) |*coeffN, coeffd| coeffN.* -= coeffd;
        dN = degree(&N);
    }
    return .{ .q = q, .r = N };
}

// writes the coefficients as a list; suffix follows a whole number ("" for the input, ".0" for the results)
fn show(w: *std.Io.Writer, poly: []const f64, suffix: []const u8) !void {
    try w.writeAll("[");
    for (poly, 0..) |x, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{x});
        if (x == @trunc(x)) try w.writeAll(suffix);
    }
    try w.writeAll("]");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const N = [_]f64{ -42, 0, -12, 1 };
    const D = [_]f64{ -3, 1, 0, 0 };
    try w.writeAll("POLYNOMIAL LONG DIVISION\n  ");
    try show(w, &N, "");
    try w.writeAll(" / ");
    try show(w, &D, "");
    try w.writeAll(" =\n ");
    const result = try polyDiv(init.arena.allocator(), &N, &D);
    try show(w, result.q, ".0");
    try w.writeAll(" remainder ");
    try show(w, result.r, ".0");
    try w.writeAll("\n");
    try w.flush();
}
