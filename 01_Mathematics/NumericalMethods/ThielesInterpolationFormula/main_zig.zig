// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
// Zig has no closures, so the inverse is a struct that keeps the table and the top row of rho.
const std = @import("std");

const N = 32;

const Thiele = struct {
    x: [N]f64,
    y: [N]f64,
    rho0: [N]f64,

    fn init(x: [N]f64, y: [N]f64) Thiele {
        var rho: [N][N]f64 = undefined;
        for (0..N) |i| rho[i][0] = y[i];
        for (0..N - 1) |i| {
            rho[i][1] = (x[i] - x[i + 1]) / (rho[i][0] - rho[i + 1][0]);
        }
        for (2..N) |i| {
            for (0..N - i) |j| {
                rho[j][i] = (x[j] - x[j + i]) / (rho[j][i - 1] - rho[j + 1][i - 1]) + rho[j + 1][i - 2];
            }
        }
        return .{ .x = x, .y = y, .rho0 = rho[0] };
    }

    fn interpolate(self: *const Thiele, xin: f64) f64 {
        var a: f64 = 0.0;
        var i: usize = N - 1;
        while (i > 1) : (i -= 1) {
            a = (xin - self.x[i - 1]) / (self.rho0[i] - self.rho0[i - 2] + a);
        }
        return self.y[0] + (xin - self.x[0]) / (self.rho0[1] + a);
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // task 1: build 32 row trig table
    var x_val: [N]f64 = undefined;
    var t_sin: [N]f64 = undefined;
    var t_cos: [N]f64 = undefined;
    var t_tan: [N]f64 = undefined;
    for (0..N) |i| {
        x_val[i] = @as(f64, @floatFromInt(i)) * 0.05;
        t_sin[i] = @sin(x_val[i]);
        t_cos[i] = @cos(x_val[i]);
        t_tan[i] = @tan(x_val[i]);
    }

    // task 2: define inverses
    const i_sin = Thiele.init(t_sin, x_val);
    const i_cos = Thiele.init(t_cos, x_val);
    const i_tan = Thiele.init(t_tan, x_val);

    // task 3: demonstrate identities
    try w.print("{d:.10}\n", .{6 * i_sin.interpolate(0.5)});
    try w.print("{d:.10}\n", .{3 * i_cos.interpolate(0.5)});
    try w.print("{d:.10}\n", .{4 * i_tan.interpolate(1.0)});
    try w.flush();
}
