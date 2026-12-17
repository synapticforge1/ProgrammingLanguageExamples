// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const bars = [8][]const u8{ "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" };

fn sparkline(w: *std.Io.Writer, line: []const u8) !void {
    var nums: [64]f64 = undefined;
    var n: usize = 0;
    var it = std.mem.tokenizeAny(u8, line, " ,");
    while (it.next()) |tok| {
        nums[n] = try std.fmt.parseFloat(f64, tok);
        n += 1;
    }
    var mn = nums[0];
    var mx = nums[0];
    for (nums[0..n]) |v| {
        mn = @min(mn, v);
        mx = @max(mx, v);
    }
    try w.print("\nNumbers: {s}\n", .{line});
    try w.print("  min: {d:.6}; max: {d:.6}\n  ", .{ mn, mx });
    for (nums[0..n]) |v| {
        const i: usize = @min(7, @as(usize, @intFromFloat((v - mn) / (mx - mn) * 8)));
        try w.writeAll(bars[i]);
    }
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try sparkline(w, "0 0 1 1");
    try sparkline(w, " 0 1 19 20");
    try sparkline(w, " 0 999 4000 4999 7000 7999");
    try sparkline(w, "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1");
    try sparkline(w, "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ");
    try w.flush();
}
