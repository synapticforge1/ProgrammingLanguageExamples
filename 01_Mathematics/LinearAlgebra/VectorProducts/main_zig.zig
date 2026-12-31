// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Vec = [3]i64;

fn crossp(a: Vec, b: Vec) Vec {
    return .{ a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0] };
}

fn dotp(a: Vec, b: Vec) i64 {
    var sum: i64 = 0;
    for (a, b) |x, y| sum += x * y;
    return sum;
}

fn scalartriplep(a: Vec, b: Vec, c: Vec) i64 {
    return dotp(a, crossp(b, c));
}

fn vectortriplep(a: Vec, b: Vec, c: Vec) Vec {
    return crossp(a, crossp(b, c));
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const a: Vec = .{ 3, 4, 5 };
    const b: Vec = .{ 4, 3, 5 };
    const c: Vec = .{ -5, -12, -13 };

    try w.print("a = ({d}, {d}, {d});  b = ({d}, {d}, {d});  c = ({d}, {d}, {d})\n", .{ a[0], a[1], a[2], b[0], b[1], b[2], c[0], c[1], c[2] });
    try w.print("a . b = {d}\n", .{dotp(a, b)});
    const ab = crossp(a, b);
    try w.print("a x b = ({d}, {d}, {d})\n", .{ ab[0], ab[1], ab[2] });
    try w.print("a . (b x c) = {d}\n", .{scalartriplep(a, b, c)});
    const t = vectortriplep(a, b, c);
    try w.print("a x (b x c) = ({d}, {d}, {d})\n", .{ t[0], t[1], t[2] });
    try w.flush();
}
