// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
const std = @import("std");

const Stats = struct { sd: f64, mean: f64 };

var state: u64 = 1;

fn nextNumber() f64 {
    state = state * 48271 % 2147483647;
    return @as(f64, @floatFromInt(state)) / 2147483647.0;
}

fn sd1(numbers: []const f64) Stats {
    if (numbers.len == 0) return .{ .sd = 0, .mean = 0 };
    const n: f64 = @floatFromInt(numbers.len);
    var sum: f64 = 0;
    for (numbers) |x| sum += x;
    const mean = sum / n;
    var squares: f64 = 0;
    for (numbers) |x| squares += (x - mean) * (x - mean);
    return .{ .sd = @sqrt(squares / n), .mean = mean };
}

fn sd2(numbers: []const f64) Stats {
    if (numbers.len == 0) return .{ .sd = 0, .mean = 0 };
    var sx: f64 = 0;
    var sxx: f64 = 0;
    var n: f64 = 0;
    for (numbers) |x| {
        sx += x;
        sxx += x * x;
        n += 1;
    }
    return .{ .sd = @sqrt(n * sxx - sx * sx) / n, .mean = sx / n };
}

fn histogram(w: *std.Io.Writer, numbers: []const f64) !void {
    var h: [10]usize = @splat(0);
    const maxwidth = 50; // characters
    for (numbers) |n| h[@intFromFloat(n * 10)] += 1;
    const mx = std.mem.max(usize, &h);
    try w.writeAll("\n");
    for (h, 0..) |i, n| {
        try w.print("{d:.1}: ", .{@as(f64, @floatFromInt(n)) / 10});
        try w.splatByteAll('+', i * maxwidth / mx);
        try w.writeAll("\n");
    }
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var size: usize = 10;
    while (size <= 100000) : (size *= 10) {
        const n = try init.gpa.alloc(f64, size);
        defer init.gpa.free(n);
        for (n) |*x| x.* = nextNumber();
        try w.print("\n##\n## {d} numbers\n##\n", .{size});
        const a = sd1(n);
        try w.print("  Naive  method: sd: {d:.6}, mean: {d:.6}\n", .{ a.sd, a.mean });
        const b = sd2(n);
        try w.print("  Second method: sd: {d:.6}, mean: {d:.6}\n", .{ b.sd, b.mean });
        try histogram(w, n);
    }
    try w.flush();
}
