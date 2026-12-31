// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sumDigits(num: i64, base: u64) u64 {
    var n: u64 = @abs(num);
    var sum: u64 = 0;
    while (n >= base) {
        sum += n % base;
        n /= base;
    }
    return sum + n;
}

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("{d}\n", .{sumDigits(1, 10)});
    try w.print("{d}\n", .{sumDigits(12345, 10)});
    try w.print("{d}\n", .{sumDigits(-123045, 10)});
    try w.print("{d}\n", .{sumDigits(0xfe, 16)});
    try w.print("{d}\n", .{sumDigits(0xf0e, 16)});
    try w.flush();
}
