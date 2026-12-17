// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Result = struct { sum: i32, difference: i32 };

fn addsub(x: i32, y: i32) Result {
    return .{ .sum = x + y, .difference = x - y };
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const r = addsub(33, 12);
    try w.print("33 + 12 = {d}\n", .{r.sum});
    try w.print("33 - 12 = {d}\n", .{r.difference});
    try w.flush();
}
