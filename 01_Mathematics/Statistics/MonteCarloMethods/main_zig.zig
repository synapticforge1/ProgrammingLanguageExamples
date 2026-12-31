// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
const std = @import("std");

const m: i64 = 2147483647;
var state: i64 = 1;

fn coordinate() i64 {
    state = @rem(state * 48271, m);
    return 2 * state - m;
}

fn estimatePi(throws: u32) f64 {
    var hits: u32 = 0;
    for (0..throws) |_| {
        const x = coordinate();
        const y = coordinate();
        if (x * x + y * y < m * m) hits += 1;
    }
    return 4.0 * @as(f64, @floatFromInt(hits)) / @as(f64, @floatFromInt(throws));
}

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    for ([_]u32{ 1_000, 1_000_000, 10_000_000 }) |throws| {
        try w.print("{d:.7}\n", .{estimatePi(throws)});
    }
    try w.flush();
}
