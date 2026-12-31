// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: std.Random.floatNorm.
const std = @import("std");

var state: u64 = 1;

/// the next uniform value, never 0
fn uniform() f64 {
    state = state * 48271 % 2147483647;
    return @as(f64, @floatFromInt(state)) / 2147483647.0;
}

fn normalValues(data: []f64, mean: f64, stddev: f64) void {
    var i: usize = 0;
    while (i < data.len) : (i += 2) {
        const r = stddev * @sqrt(-2.0 * @log(uniform()));
        const angle = 2.0 * std.math.pi * uniform();
        data[i] = mean + r * @cos(angle);
        if (i + 1 < data.len) data[i + 1] = mean + r * @sin(angle);
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const data = try init.gpa.alloc(f64, 100000);
    defer init.gpa.free(data);
    normalValues(data, 50, 4);

    const size: f64 = @floatFromInt(data.len);
    var sum: f64 = 0;
    for (data) |x| sum += x;
    const mn = sum / size;
    var squares: f64 = 0;
    for (data) |x| squares += (x - mn) * (x - mn);
    const sd = @sqrt(squares / size);
    const min_val, const max_val = std.mem.minMax(f64, data);
    try w.print("Sample mean = {d:.9}; Stddev = {d:.9}; max = {d:.9}; min = {d:.9} for {d} values\n", .{ mn, sd, max_val, min_val, data.len });

    // Histogram calculation
    var bins: [50]u32 = @splat(0);
    const bin_width = (max_val - min_val) / @as(f64, @floatFromInt(bins.len));
    for (data) |value| {
        const bin_index: usize = @intFromFloat((value - min_val) / bin_width);
        bins[@min(bin_index, bins.len - 1)] += 1; // the largest value lies on the last edge
    }

    try w.writeAll("Histogram data:\n");
    for (bins, 0..) |count, index| {
        const bin_start = min_val + @as(f64, @floatFromInt(index)) * bin_width;
        try w.print("Bin {d}: [{d:.2}, {d:.2}] Count: {d}\n", .{ index + 1, bin_start, bin_start + bin_width, count });
    }
    try w.flush();
}
