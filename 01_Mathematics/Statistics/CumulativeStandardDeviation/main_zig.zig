// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (the new stdout writer) and from f32 to f64, which the 14 printed digits need. See ATTRIBUTION.md.
// The running sums are the state; the loop takes one number at a time.
const std = @import("std");

// 14 significant digits (D74): "{e:.13}" has 13 after the point; read back, "{d}" gives the shortest form, and a whole number gets ".0"
fn fmt(x: f64, buf: []u8) ![]const u8 {
    const rounded = try std.fmt.parseFloat(f64, try std.fmt.bufPrint(buf, "{e:.13}", .{x}));
    const s = try std.fmt.bufPrint(buf, "{d}", .{rounded});
    if (std.mem.indexOfScalar(u8, s, '.') != null) return s;
    @memcpy(buf[s.len..][0..2], ".0");
    return buf[0 .. s.len + 2];
}

pub fn main(init: std.process.Init) !void {
    var out: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &out);
    const stdout = &fw.interface;
    const arr = [_]f64{ 2, 4, 4, 4, 5, 5, 7, 9 };

    var sum: f64 = 0;
    var sum2: f64 = 0;
    var count: f64 = 0;
    var buf: [64]u8 = undefined;

    for (arr) |n| {
        sum += n;
        sum2 += std.math.pow(f64, n, 2);
        count += 1;

        const cumulative: f64 = count * sum2 - std.math.pow(f64, sum, 2);
        const running_sd: f64 = std.math.sqrt(cumulative) / count;

        try stdout.print("{d}, {s}\n", .{ n, try fmt(running_sd, &buf) });
    }
    try stdout.flush();
}
