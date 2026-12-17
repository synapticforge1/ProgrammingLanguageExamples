// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");

fn f(n: u64) u64 {
    return if (n == 0) 1 else n-m(f(n-1));
}

fn m(n: u64) u64 {
    return if (n == 0) 0 else n-f(m(n-1));
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll("[");
    for (0..20) |n| {
        try w.print("{s}{d}", .{ if (n > 0) ", " else "", f(n) });
    }
    try w.writeAll("]\n[");
    for (0..20) |n| {
        try w.print("{s}{d}", .{ if (n > 0) ", " else "", m(n) });
    }
    try w.writeAll("]\n");
    try w.flush();
}
