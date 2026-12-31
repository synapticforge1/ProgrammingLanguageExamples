// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn euler(w: *std.Io.Writer, f: *const fn (f64, f64) f64, y0: f64, a: f64, b: f64, h: f64) !void {
    var t = a;
    var y = y0;
    while (t <= b) {
        try w.print("{d: >6.3} {d: >6.3}\n", .{ t, y });
        t += h;
        y += h * f(t, y);
    }
}

fn newtoncooling(time: f64, temp: f64) f64 {
    _ = time;
    return -0.07 * (temp - 20);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try euler(w, newtoncooling, 100, 0, 100, 10);
    try w.flush();
}
