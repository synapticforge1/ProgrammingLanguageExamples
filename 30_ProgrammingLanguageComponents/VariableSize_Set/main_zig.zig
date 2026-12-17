// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no default types for variables: each one is declared with a type, and arbitrary widths such as u3 exist.
const std = @import("std");
const Complex = std.math.Complex;

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const i: i32 = 5;
    const r: u21 = '5'; // a Unicode code point
    const f: f64 = 5.0;
    const c = Complex(f64).init(0, 5);
    try w.print("i: {d} bytes\n", .{@sizeOf(@TypeOf(i))});
    try w.print("r: {d} bytes\n", .{@sizeOf(@TypeOf(r))});
    try w.print("f: {d} bytes\n", .{@sizeOf(@TypeOf(f))});
    try w.print("c: {d} bytes\n", .{@sizeOf(@TypeOf(c))});
    const iMin: i8 = 5;
    const rMin: u8 = '5';
    const fMin: f32 = 5.0;
    const cMin = Complex(f32).init(0, 5);
    try w.print("iMin: {d} bytes\n", .{@sizeOf(@TypeOf(iMin))});
    try w.print("rMin: {d} bytes\n", .{@sizeOf(@TypeOf(rMin))});
    try w.print("fMin: {d} bytes\n", .{@sizeOf(@TypeOf(fMin))});
    try w.print("cMin: {d} bytes\n", .{@sizeOf(@TypeOf(cMin))});
    try w.print("u3: {d} bits stored in {d} bytes\n", .{ @bitSizeOf(u3), @sizeOf(u3) });
    try w.flush();
}
