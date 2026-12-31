// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md.
const std = @import("std");

fn cholesky(mat: []const f64, n: usize, allocator: std.mem.Allocator) ![]f64 {
    const res = try allocator.alloc(f64, mat.len);
    @memset(res, 0.0);
    
    for (0..n) |i| {
        for (0..i+1) |j| {
            var s: f64 = 0.0;
            for (0..j) |k| {
                s += res[i * n + k] * res[j * n + k];
            }
            
            res[i * n + j] = if (i == j) 
                std.math.sqrt(mat[i * n + i] - s) 
            else 
                (1.0 / res[j * n + j] * (mat[i * n + j] - s));
        }
    }
    return res;
}

fn showMatrix(w: *std.Io.Writer, matrix: []const f64, n: usize) !void {
    for (0..n) |i| {
        for (0..n) |j| {
            if (j > 0) try w.writeAll(", ");
            try w.print("{d: >9.5}", .{matrix[i * n + j]});
        }
        try w.writeAll("\n");
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const allocator = init.gpa;

    const m1 = [_]f64{
        25.0, 15.0, -5.0,
        15.0, 18.0,  0.0,
        -5.0,  0.0, 11.0,
    };
    const res1 = try cholesky(&m1, 3, allocator);
    defer allocator.free(res1);

    const m2 = [_]f64{
        18.0, 22.0,  54.0,  42.0,
        22.0, 70.0,  86.0,  62.0,
        54.0, 86.0, 174.0, 134.0,
        42.0, 62.0, 134.0, 106.0,
    };
    const res2 = try cholesky(&m2, 4, allocator);
    defer allocator.free(res2);

    try w.writeAll("Test 1: \n");
    try showMatrix(w, &m1, 3);
    try w.writeAll("\nLower Cholesky 1: \n");
    try showMatrix(w, res1, 3);
    try w.writeAll("\nTest 2: \n");
    try showMatrix(w, &m2, 4);
    try w.writeAll("\nLower Cholesky 2: \n");
    try showMatrix(w, res2, 4);
    try w.flush();
}
