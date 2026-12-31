// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const Managed = std.math.big.int.Managed;

fn generateFibonacci(allocator: std.mem.Allocator, n: usize) ![]Managed {
    const fib = try allocator.alloc(Managed, n);
    for (fib, 0..) |*f, i| {
        f.* = try Managed.initSet(allocator, 1);
        if (i >= 2) try f.add(&fib[i - 2], &fib[i - 1]);
    }
    return fib;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const allocator = init.arena.allocator();

    const numbers = try generateFibonacci(allocator, 1000);

    var first_digits: [10]u32 = @splat(0);
    for (numbers) |number| {
        const text = try number.toString(allocator, 10, .lower);
        first_digits[text[0] - '0'] += 1;
    }

    try w.print("{s:<12}{s:<12}{s:<12}\n", .{ "digit", "actual", "expected" });
    for (1..10) |i| {
        const actual = @as(f64, @floatFromInt(first_digits[i])) / @as(f64, @floatFromInt(numbers.len));
        const expected = @log10(1.0 + 1.0 / @as(f64, @floatFromInt(i)));
        try w.print("{d:<12}{d:<12.6}{d:<12.6}\n", .{ i, actual, expected });
    }
    try w.flush();
}
