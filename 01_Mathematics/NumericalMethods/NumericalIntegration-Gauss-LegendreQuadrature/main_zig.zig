// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const max_n = 9;

/// The n-point Gauss-Legendre rule: the coefficients of the polynomials up to degree n, the roots and the weights.
const Legendre = struct {
    n: usize,
    lcoef: [max_n + 1][max_n + 1]f64 = @splat(@splat(0)),
    lroots: [max_n]f64 = undefined,
    weight: [max_n]f64 = undefined,

    fn init(n: usize) Legendre {
        var self: Legendre = .{ .n = n };
        self.coef();
        self.roots();
        return self;
    }

    fn coef(self: *Legendre) void {
        const c = &self.lcoef;
        c[0][0] = 1;
        c[1][1] = 1;
        for (2..self.n + 1) |n| {
            const d: f64 = @floatFromInt(n);
            c[n][0] = -(d - 1) * c[n - 2][0] / d;
            for (1..n + 1) |i| {
                c[n][i] = ((2 * d - 1) * c[n - 1][i - 1] - (d - 1) * c[n - 2][i]) / d;
            }
        }
    }

    fn eval(self: *const Legendre, n: usize, x: f64) f64 {
        var s = self.lcoef[n][n];
        var i = n;
        while (i > 0) : (i -= 1) s = s * x + self.lcoef[n][i - 1];
        return s;
    }

    fn diff(self: *const Legendre, x: f64) f64 {
        const d: f64 = @floatFromInt(self.n);
        return d * (x * self.eval(self.n, x) - self.eval(self.n - 1, x)) / (x * x - 1);
    }

    fn roots(self: *Legendre) void {
        const d: f64 = @floatFromInt(self.n);
        for (0..self.n) |i| {
            var x = @cos(std.math.pi * (@as(f64, @floatFromInt(i)) + 0.75) / (d + 0.5));
            // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
            while (true) {
                const x1 = x;
                x -= self.eval(self.n, x) / self.diff(x);
                if (@abs(x - x1) <= 1e-14) break;
            }
            self.lroots[i] = x;
            const dx = self.diff(x);
            self.weight[i] = 2 / ((1 - x * x) * dx * dx);
        }
    }

    fn integrate(self: *const Legendre, f: *const fn (f64) f64, a: f64, b: f64) f64 {
        const c1 = (b - a) / 2;
        const c2 = (b + a) / 2;
        var sum: f64 = 0;
        for (self.lroots[0..self.n], self.weight[0..self.n]) |r, w| sum += w * f(c1 * r + c2);
        return c1 * sum;
    }
};

fn exp(x: f64) f64 {
    return @exp(x);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    for (3..max_n + 1) |n| {
        const rule: Legendre = .init(n);
        // 8 decimals are 10 significant digits here; the trailing zeros go
        var text: [64]u8 = undefined;
        const s = try std.fmt.bufPrint(&text, "{d:.8}", .{rule.integrate(&exp, -3, 3)});
        try w.print("{d}   {s}\n", .{ n, std.mem.trimEnd(u8, s, "0") });
    }
    try w.flush();
}
