// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
const std = @import("std");

const m: i64 = 2147483647;
var state: i64 = 1;

fn dice5() usize {
    state = @rem(state * 48271, m);
    return @intCast(@divTrunc(state * 5, m) + 1);
}

/// Assumes gen() returns a value from 1 to n; tolerance is in percent.
fn check(w: *std.Io.Writer, gen: *const fn () usize, comptime n: usize, count: u32, tolerance: f64) !bool {
    // Note (Zig 0.17): with a width, {d} prints a positive signed number with a plus sign (+154), so the counts are unsigned.
    var bins: [n]u32 = @splat(0);
    for (0..count) |_| bins[gen() - 1] += 1;

    const expected: u32 = count / @as(u32, n);
    const max_error: u32 = @intFromFloat(@as(f64, @floatFromInt(expected)) * tolerance / 100.0);
    try w.print("Repetitions = {d}, Expected = {d}\n", .{ count, expected });
    try w.print("Tolerance = {d}%, Max Error = {d}\n\n", .{ tolerance, max_error });
    try w.print("Integer   Occurrences   Error  Acceptable\n", .{});
    var flat = true;
    for (bins, 1..) |v, k| {
        const err = if (v > expected) v - expected else expected - v;
        const ok = err <= max_error;
        if (!ok) flat = false;
        try w.print("  {d}        {d:>5}      {d:>5}     {s}\n", .{ k, v, err, if (ok) "Yes" else "No" });
    }
    return flat;
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const first = try check(w, dice5, 5, 1_000_000, 0.5);
    try w.print("\nAcceptable overall: {s}\n\n", .{if (first) "Yes" else "No"});
    const second = try check(w, dice5, 5, 100_000, 0.5);
    try w.print("\nAcceptable overall: {s}\n", .{if (second) "Yes" else "No"});
    try w.flush();
}
