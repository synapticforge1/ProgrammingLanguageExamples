// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Transliterated from main_v.v (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// solve returns x with a * x = b (a square, non-singular), using
// Gaussian elimination with partial pivoting.
fn solve(comptime n: usize, a: [n][n]f64, b: [n]f64) [n]f64 {
    var m = a;
    var x = b;
    for (0..n) |col| {
        var piv = col;
        for (col + 1..n) |r| {
            if (@abs(m[r][col]) > @abs(m[piv][col])) piv = r;
        }
        if (piv != col) {
            std.mem.swap([n]f64, &m[col], &m[piv]);
            std.mem.swap(f64, &x[col], &x[piv]);
        }
        for (col + 1..n) |r| {
            const factor = m[r][col] / m[col][col];
            for (col..n) |c| m[r][c] -= factor * m[col][c];
            x[r] -= factor * x[col];
        }
    }
    var out: [n]f64 = undefined;
    var i = n;
    while (i > 0) {
        i -= 1;
        var s = x[i];
        for (i + 1..n) |c| s -= m[i][c] * out[c];
        out[i] = s / m[i][i];
    }
    return out;
}

// polyfit returns the coefficients (highest degree first) of the
// polynomial of that degree minimising the squared error on (xs, ys).
fn polyfit(comptime len: usize, xs: [len]f64, ys: [len]f64, comptime degree: usize) [degree + 1]f64 {
    const m = degree + 1;
    // Powers of x, computed once: xp[k][i] = xs[i]^k.
    var xp: [2 * degree + 1][len]f64 = undefined;
    xp[0] = @splat(1.0);
    for (1..xp.len) |k| {
        for (xs, 0..) |v, i| xp[k][i] = xp[k - 1][i] * v;
    }
    // Normal equations: a[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
    var a: [m][m]f64 = undefined;
    var b: [m]f64 = undefined;
    for (0..m) |p| {
        for (0..m) |q| {
            var s: f64 = 0.0;
            for (xp[p + q]) |v| s += v;
            a[p][q] = s;
        }
        var s: f64 = 0.0;
        for (ys, 0..) |y, i| s += y * xp[p][i];
        b[p] = s;
    }
    var coeffs = solve(m, a, b); // ascending powers: b[0] + b[1] x + ...
    std.mem.reverse(f64, &coeffs);
    return coeffs;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const xs = [_]f64{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
    const ys = [_]f64{ 1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321 };
    const c = polyfit(xs.len, xs, ys, 2);
    try w.print("Coefficients (High to Low): [{d:.1}, {d:.1}, {d:.1}]\n", .{ c[0], c[1], c[2] });
    try w.print("Equation: {d:.1}x^2 + {d:.1}x + {d:.1}\n", .{ c[0], c[1], c[2] });
    try w.flush();
}
