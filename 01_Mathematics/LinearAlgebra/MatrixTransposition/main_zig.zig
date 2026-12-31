// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const N = 3;

fn transpose(m: [N][N]i32) [N][N]i32 {
    var t: [N][N]i32 = undefined;
    for (0..N) |col| {
        for (0..N) |row| {
            t[col][row] = m[row][col];
        }
    }
    return t;
}

fn printMatrix(w: *std.Io.Writer, label: []const u8, m: [N][N]i32) !void {
    try w.print("{s}:\n", .{label});
    for (m) |row| {
        try w.print("  [", .{});
        for (row, 0..) |v, i| {
            if (i > 0) try w.print(", ", .{});
            try w.print("{d}", .{v});
        }
        try w.print("]\n", .{});
    }
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const lls = [N][N]i32{
        .{ 1, 2, 3 },
        .{ 4, 5, 6 },
        .{ 7, 8, 9 },
    };
    try printMatrix(w, "Original", lls);
    try printMatrix(w, "Transposed", transpose(lls));
    try w.flush();
}
