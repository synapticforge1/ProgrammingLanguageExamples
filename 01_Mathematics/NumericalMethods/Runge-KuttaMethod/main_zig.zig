// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
const std = @import("std");

const n = 100;

fn rk4(deriv: *const fn (f64, f64) f64, x0: f64, y0: f64, x1: f64, vx: *[n + 1]f64, vy: *[n + 1]f64) void {
    const h = (x1 - x0) / @as(f64, n);
    var x = x0;
    var y = y0;
    vx[0] = x;
    vy[0] = y;

    for (1..n + 1) |i| {
        const k1 = h * deriv(x, y);
        const k2 = h * deriv(x + 0.5 * h, y + 0.5 * k1);
        const k3 = h * deriv(x + 0.5 * h, y + 0.5 * k2);
        const k4 = h * deriv(x + h, y + k3);
        x = x0 + @as(f64, @floatFromInt(i)) * h;
        y = y + (k1 + k2 + k2 + k3 + k3 + k4) / 6;
        vx[i] = x;
        vy[i] = y;
    }
}

fn f(x: f64, y: f64) f64 {
    return x * @sqrt(y);
}

// "%+.4e": {e} writes no plus sign and e-7 instead of e-07
fn exponential(buf: []u8, x: f64) ![]const u8 {
    var tmp: [32]u8 = undefined;
    const s = try std.fmt.bufPrint(&tmp, "{e:.4}", .{@abs(x)});
    const e = std.mem.indexOfScalar(u8, s, 'e').?;
    const exponent = try std.fmt.parseInt(i32, s[e + 1 ..], 10);
    const sign: u8 = if (x < 0) '-' else '+';
    const exp_sign: u8 = if (exponent < 0) '-' else '+';
    return std.fmt.bufPrint(buf, "{c}{s}e{c}{d:0>2}", .{ sign, s[0..e], exp_sign, @abs(exponent) });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var vx: [n + 1]f64 = undefined;
    var vy: [n + 1]f64 = undefined;
    rk4(f, 0, 1, 10, &vx, &vy);

    var i: usize = 0;
    while (i <= n) : (i += 10) {
        const x = vx[i];
        const y = vy[i];
        const q = 4 + x * x;
        const relative_error = y - q * q / 16;
        var ebuf: [32]u8 = undefined;
        try w.print("y({d: >4.1}) ={d: >10.5} (relative error:{s: >12})\n", .{ x, y, try exponential(&ebuf, relative_error) });
    }
    try w.flush();
}
