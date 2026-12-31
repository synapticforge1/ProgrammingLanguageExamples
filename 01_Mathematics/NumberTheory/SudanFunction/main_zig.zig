// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn F(n: i32, x: i32, y: i32) i32 {
    if (n == 0) {
        return x + y;
    } else if (y == 0) {
        return x;
    }
    return F(n - 1, F(n, x, y - 1), F(n, x, y - 1) + y);
}

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("F(1,3,3) =  {d}\n", .{F(1, 3, 3)});
    try w.flush();
}
