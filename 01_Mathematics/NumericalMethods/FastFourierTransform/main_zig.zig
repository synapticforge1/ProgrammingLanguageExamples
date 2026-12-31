// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const Complex = std.math.Complex(f64);

fn fft(gpa: std.mem.Allocator, x: []const Complex) ![]const Complex {
    const N = x.len;
    if (N <= 1) return x;
    const evens = try gpa.alloc(Complex, N / 2);
    const odds = try gpa.alloc(Complex, N / 2);
    for (0..N / 2) |i| {
        evens[i] = x[2 * i];
        odds[i] = x[2 * i + 1];
    }
    const even = try fft(gpa, evens);
    const odd = try fft(gpa, odds);
    const result = try gpa.alloc(Complex, N);
    for (0..N / 2) |k| {
        const angle = -2.0 * std.math.pi * @as(f64, @floatFromInt(k)) / @as(f64, @floatFromInt(N));
        const t = Complex.init(@cos(angle), @sin(angle)).mul(odd[k]);
        result[k] = even[k].add(t);
        result[k + N / 2] = even[k].sub(t);
    }
    return result;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const input = [_]f64{ 1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0 };
    var x: [input.len]Complex = undefined;
    for (input, 0..) |v, i| x[i] = Complex.init(v, 0.0);
    // the arena frees every level's arrays at exit
    const result = try fft(init.arena.allocator(), &x);
    for (result, 0..) |f, i| {
        if (i > 0) try w.writeAll(" ");
        try w.print("{d:.3}", .{f.magnitude()});
    }
    try w.writeAll("\n");
    try w.flush();
}
