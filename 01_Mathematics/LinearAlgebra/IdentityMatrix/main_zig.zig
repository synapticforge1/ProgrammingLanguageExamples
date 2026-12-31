// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const n = 5;
    var matrix = std.mem.zeroes([n][n]i32);
    for (0..n) |i| matrix[i][i] = 1;
    try w.print("\nIdentity_Matrix_n5: \n\n", .{});
    for (matrix) |row| {
        try w.print("[", .{});
        for (row, 0..) |v, j| try w.print("{s}{d}", .{ if (j == 0) "" else ", ", v });
        try w.print("]\n", .{});
    }
    try w.flush();
}
