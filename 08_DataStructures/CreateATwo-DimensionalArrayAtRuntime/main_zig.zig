// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const allocator = init.gpa;
    const rows: usize = 4;
    const cols: usize = 5;

    const data = try allocator.alloc(i32, rows * cols);
    defer allocator.free(data);
    const array = try allocator.alloc([]i32, rows);
    defer allocator.free(array);
    for (array, 0..) |*r, i| r.* = data[i * cols .. (i + 1) * cols];

    for (array, 0..) |r, i| {
        for (r, 0..) |*e, j| e.* = @intCast(1 + i + j);
    }

    for (array) |r| {
        try w.writeAll("[ ");
        for (r, 0..) |e, j| {
            if (j > 0) try w.writeAll(", ");
            try w.print("{d}", .{e});
        }
        try w.writeAll(" ]\n");
    }
    try w.flush();
}
