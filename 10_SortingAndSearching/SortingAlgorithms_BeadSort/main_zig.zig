// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn beadSort(a: []usize, beads: []u8) void {
    const n = a.len;
    var mx: usize = a[0];
    for (a) |v| {
        if (v > mx) mx = v;
    }
    @memset(beads[0 .. n * mx], 0);
    for (0..n) |i| {
        for (0..a[i]) |j| beads[i * mx + j] = 1;
    }
    for (0..mx) |j| {
        var sum: usize = 0;
        for (0..n) |i| {
            sum += beads[i * mx + j];
            beads[i * mx + j] = 0;
        }
        for (n - sum..n) |i| beads[i * mx + j] = 1;
    }
    for (0..n) |i| {
        var j: usize = 0;
        while (j < mx and beads[i * mx + j] == 1) j += 1;
        a[i] = j;
    }
}

fn show(w: *std.Io.Writer, a: []const usize) !void {
    for (a, 0..) |v, i| {
        if (i > 0) try w.writeAll(" ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var x = [_]usize{ 5, 3, 1, 7, 4, 1, 1, 20 };
    var beads: [8 * 20]u8 = undefined;
    try show(w, &x);
    beadSort(&x, &beads);
    try show(w, &x);
    try w.flush();
}
