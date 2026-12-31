// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const values = [_]i32{ 0, 1, -1, 42, -42, 2147483647, -2147483648 };
    for (values) |n| {
        const b: u32 = @bitCast(n);
        const plus_one: u32 = ~b +% 1;
        const result: i32 = @bitCast(plus_one);
        try w.print("n={d} bits={b:0>32} flipped={b:0>32} plus_one={b:0>32} result={d}\n", .{ n, b, ~b, plus_one, result });
    }
    try w.flush();
}
