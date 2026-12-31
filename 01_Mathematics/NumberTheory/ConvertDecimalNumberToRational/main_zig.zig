// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Transliterated from main_ts.ts (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn toFraction(w: *std.Io.Writer, x: f64) !void {
    const tolerance: f64 = 0.0;
    var h1: f64 = 1.0;
    var h2: f64 = 0.0;
    var k1: f64 = 0.0;
    var k2: f64 = 1.0;
    var b = x;
    while (true) {
        const a = @floor(b);
        var aux = h1;
        h1 = a * h1 + h2;
        h2 = aux;
        aux = k1;
        k1 = a * k1 + k2;
        k2 = aux;
        b = 1 / (b - a);
        if (!(@abs(x - h1 / k1) > x * tolerance)) break;
    }
    try w.print("{d}/{d}", .{ @as(i64, @intFromFloat(@round(h1))), @as(i64, @intFromFloat(@round(k1))) });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const floats = [_]f64{ 0.9054054, 0.518518, 0.75 };
    for (floats) |d| {
        try w.print("{d} ", .{d});
        try toFraction(w, d);
        try w.print("\n", .{});
    }
    const strings = [_][]const u8{ "0.9054054", "0.518518", "0.75" };
    for (strings) |s| {
        try w.print("{s} ", .{s});
        try toFraction(w, try std.fmt.parseFloat(f64, s));
        try w.print("\n", .{});
    }
    try w.flush();
}
