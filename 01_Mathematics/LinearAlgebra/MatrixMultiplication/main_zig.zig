// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const rows1 = 4;
const inner = 3;
const cols2 = 4;

fn matrixMultiply(a: *const [rows1][inner]f64, b: *const [inner][cols2]f64) [rows1][cols2]f64 {
    var result = std.mem.zeroes([rows1][cols2]f64);
    for (0..rows1) |i| {
        for (0..cols2) |j| {
            for (0..inner) |k| {
                result[i][j] += a[i][k] * b[k][j];
            }
        }
    }
    return result;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const m1 = [rows1][inner]f64{
        .{ -1.0, 1.0, 4.0 },
        .{ 6.0, -4.0, 2.0 },
        .{ -3.0, 5.0, 0.0 },
        .{ 3.0, 7.0, -2.0 },
    };
    const m2 = [inner][cols2]f64{
        .{ -1.0, 1.0, 4.0, 8.0 },
        .{ 6.0, 9.0, 10.0, 2.0 },
        .{ 11.0, -4.0, 5.0, -3.0 },
    };

    const result = matrixMultiply(&m1, &m2);
    for (result) |row| {
        try w.writeAll("[");
        for (row, 0..) |val, j| {
            if (j > 0) try w.writeAll(", ");
            try w.print("{d:>8.2}", .{val});
        }
        try w.writeAll("]\n");
    }
    try w.flush();
}
