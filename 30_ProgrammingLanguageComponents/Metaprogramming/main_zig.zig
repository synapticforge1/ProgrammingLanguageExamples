// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no macros and no preprocessor: comptime runs ordinary Zig code during compilation. The program builds a
// lookup table and a generic type at compile time, and unrolls a loop with `inline for`.
const std = @import("std");

fn Pair(comptime T: type) type {
    return struct {
        a: T,
        b: T,
        fn max(self: @This()) T {
            return if (self.a > self.b) self.a else self.b;
        }
    };
}

const squares = blk: {
    var t: [8]u32 = undefined;
    for (&t, 0..) |*e, i| e.* = @intCast(i * i);
    break :blk t;
};

fn fib(comptime n: u32) u32 {
    @setEvalBranchQuota(100000);
    return if (n < 2) n else fib(n - 1) + fib(n - 2);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("squares computed at compile time: {any}\n", .{squares});
    try w.print("fib(15) at compile time: {d}\n", .{comptime fib(15)});
    const P = Pair(i32);
    try w.print("{s}: max = {d}\n", .{ @typeName(P), (P{ .a = 3, .b = 9 }).max() });
    const names = [_][]const u8{ "alpha", "beta", "gamma" };
    inline for (names, 0..) |n, i| {
        try w.print("unrolled {d}: {s} ({d} bytes)\n", .{ i, n, n.len });
    }
    try w.flush();
}
