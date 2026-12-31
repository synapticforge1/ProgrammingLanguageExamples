// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const pow = std.math.pow;

const Ifctn = *const fn (f64) f64;

/// Numerical integration method
fn simpson38(f: Ifctn, a: f64, b: f64, n: usize) f64 {
    const h = (b - a) / @as(f64, @floatFromInt(n));
    const h1 = h / 3.0;
    var sum = f(a) + f(b);

    var j = 3 * n - 1;
    while (j > 0) : (j -= 1) {
        const l1: f64 = if (j % 3 != 0) 3.0 else 2.0;
        sum += l1 * f(a + h1 * @as(f64, @floatFromInt(j)));
    }
    return h * sum / 8.0;
}

const A = 12;
var cspace: [A]f64 = undefined;
var coefs: ?[]const f64 = null;

fn gammaSpouge(z: f64) f64 {
    const a: f64 = A;

    if (coefs == null) {
        var k1_factrl: f64 = 1.0;
        cspace[0] = @sqrt(2.0 * std.math.pi);
        for (1..A) |i| {
            const k: f64 = @floatFromInt(i);
            cspace[i] = @exp(a - k) * pow(f64, a - k, k - 0.5) / k1_factrl;
            k1_factrl *= -k;
        }
        coefs = &cspace;
    }

    var accum = coefs.?[0];
    for (coefs.?[1..], 1..) |c, k| {
        accum += c / (z + @as(f64, @floatFromInt(k)));
    }
    accum *= @exp(-(z + a)) * pow(f64, z + a, z + 0.5);
    return accum / z;
}

var aa1: f64 = 0;
fn f0(t: f64) f64 {
    return pow(f64, t, aa1) * @exp(-t);
}

fn gammaIncompleteQ(a: f64, x: f64) f64 {
    const h = 1.5e-2; // approximate integration step size

    // this cuts off the tail of the integration to speed things up
    aa1 = a - 1;
    var y = aa1;
    while (f0(y) * (x - y) > 2.0e-8 and y < x) y += 0.4;
    if (y > x) y = x;

    return 1.0 - simpson38(&f0, 0, y, @intFromFloat(y / h)) / gammaSpouge(a);
}

fn chi2UniformDistance(ds: []const f64) f64 {
    var expected: f64 = 0.0;
    for (ds) |d| expected += d;
    expected /= @floatFromInt(ds.len);

    var sum: f64 = 0.0;
    for (ds) |d| {
        const x = d - expected;
        sum += x * x;
    }
    return sum / expected;
}

fn chi2Probability(dof: usize, distance: f64) f64 {
    return gammaIncompleteQ(0.5 * @as(f64, @floatFromInt(dof)), 0.5 * distance);
}

fn chiIsUniform(dset: []const f64, significance: f64) bool {
    const dof = dset.len - 1;
    const dist = chi2UniformDistance(dset);
    return chi2Probability(dof, dist) > significance;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const dsets = [_][5]f64{
        .{ 199809, 200665, 199607, 200270, 199649 },
        .{ 522573, 244456, 139979, 71531, 21461 },
    };
    for (&dsets) |*ds| {
        try w.writeAll("Data set: [");
        for (ds, 0..) |d, i| try w.print("{s}{d}", .{ if (i > 0) ", " else "", d });
        try w.writeAll("]\n");
        const dist = chi2UniformDistance(ds);
        const dof = ds.len - 1;
        try w.print("dof: {d} distance: {d:.4}\n", .{ dof, dist });
        const prob = chi2Probability(dof, dist);
        try w.print("probability: {d:.4}\n", .{prob});
        try w.print("uniform?  {s}\n", .{if (chiIsUniform(ds, 0.05)) "Yes" else "No"});
    }
    try w.flush();
}
