// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll("Fibonacci digit multipliers: [");
    try printMultipliers(w, 1, 1, 20);
    try w.writeAll("]\n");
    var i: u32 = 0;
    while (i <= 20) : (i += 1) {
        try w.print("{d:>3}: {b:>8}\n", .{ i, zeckendorf(i) });
    }
    try w.flush();
}

/// Prints the sequence {1, 2, 3,..} from its first member >= n down to 1:
/// construct sequence on the way in, print it on the way out.
fn printMultipliers(w: *std.Io.Writer, fib0: u32, fib1: u32, n: u32) !void {
    if (fib1 < n) {
        try printMultipliers(w, fib1, fib0 + fib1, n);
        try w.writeAll(", ");
    }
    try w.print("{d}", .{fib1});
}

fn zeckendorf(n: u32) u64 {
    // initial arguments of fib0 = 1 and fib1 = 1 will produce
    // the Fibonacci sequence {1, 2, 3,..} on the stack as successive
    // values of fib1.
    return zr(1, 1, n, 0).set;
}

const Result = struct { remaining: u32, set: u64 };

fn zr(fib0: u32, fib1: u32, n: u32, bit: u6) Result {
    if (fib1 > n) return .{ .remaining = n, .set = 0 };
    // recurse.
    // construct sequence on the way in, construct ZR on the way out.
    var r = zr(fib1, fib0 + fib1, n, bit + 1);
    if (fib1 <= r.remaining) {
        r.set |= @as(u64, 1) << bit;
        r.remaining -= fib1;
    }
    return r;
}
