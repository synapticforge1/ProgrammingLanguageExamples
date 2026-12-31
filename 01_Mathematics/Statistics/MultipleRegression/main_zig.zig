// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
const std = @import("std");

fn Matrix(comptime rows: usize, comptime cols: usize) type {
    return [rows][cols]f64;
}

fn transpose(comptime rows: usize, comptime cols: usize, matrix: Matrix(rows, cols)) Matrix(cols, rows) {
    var result: Matrix(cols, rows) = undefined;
    for (0..rows) |i| {
        for (0..cols) |j| result[j][i] = matrix[i][j];
    }
    return result;
}

fn matrixMultiply(
    comptime rows: usize,
    comptime inner: usize,
    comptime cols: usize,
    a: Matrix(rows, inner),
    b: Matrix(inner, cols),
) Matrix(rows, cols) {
    var result: Matrix(rows, cols) = @splat(@splat(0.0));
    for (0..rows) |i| {
        for (0..cols) |j| {
            for (0..inner) |k| result[i][j] += a[i][k] * b[k][j];
        }
    }
    return result;
}

fn inverse(comptime n: usize, matrix: Matrix(n, n)) Matrix(n, n) {
    var augmented: Matrix(n, 2 * n) = undefined;
    for (0..n) |i| {
        for (0..n) |j| {
            augmented[i][j] = matrix[i][j];
            augmented[i][j + n] = if (i == j) 1.0 else 0.0;
        }
    }

    // Gaussian elimination
    for (0..n) |i| {
        var max_el = @abs(augmented[i][i]);
        var max_row = i;
        for (i + 1..n) |k| {
            if (@abs(augmented[k][i]) > max_el) {
                max_el = @abs(augmented[k][i]);
                max_row = k;
            }
        }

        std.mem.swap([2 * n]f64, &augmented[i], &augmented[max_row]);

        for (i + 1..n) |k| {
            const factor = augmented[k][i] / augmented[i][i];
            for (i..2 * n) |j| augmented[k][j] -= factor * augmented[i][j];
        }
    }

    // Back substitution
    var i: usize = n;
    while (i > 0) {
        i -= 1;
        for (0..i) |j| {
            const factor = augmented[j][i] / augmented[i][i];
            for (i..2 * n) |k| augmented[j][k] -= factor * augmented[i][k];
        }
        const divisor = augmented[i][i];
        for (i..2 * n) |j| augmented[i][j] /= divisor;
    }

    var result: Matrix(n, n) = undefined;
    for (0..n) |r| {
        for (0..n) |c| result[r][c] = augmented[r][c + n];
    }
    return result;
}

pub fn main(init: std.process.Init) !void {
    const height = [_]f64{
        1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83,
    };
    const weight = [_]f64{
        52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92,
        72.19, 74.46,
    };
    const m = height.len;

    // X matrix: [1.0, h, h^2]
    var x: Matrix(m, 3) = undefined;
    // y matrix: [w]
    var y: Matrix(m, 1) = undefined;
    for (height, weight, 0..) |h, w, i| {
        x[i] = .{ 1.0, h, h * h };
        y[i] = .{w};
    }

    const xt = transpose(m, 3, x);
    const xtx = matrixMultiply(3, m, 3, xt, x);
    const xtx_inv = inverse(3, xtx);
    const xtx_inv_xt = matrixMultiply(3, 3, m, xtx_inv, xt);
    const result = matrixMultiply(3, m, 1, xtx_inv_xt, y);

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;
    try out.writeAll("[");
    for (result, 0..) |row, i| {
        if (i > 0) try out.writeAll(" ");
        try out.print("{d:.4}", .{row[0]});
    }
    try out.writeAll("]\n");
    try out.flush();
}
