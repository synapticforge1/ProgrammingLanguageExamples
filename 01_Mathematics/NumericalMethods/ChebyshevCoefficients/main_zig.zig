// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
const std = @import("std");
const pi = std.math.pi;

fn testFunc(x: f64) f64 {
    return @cos(x);
}

fn mapper(x: f64, min_x: f64, max_x: f64, min_to: f64, max_to: f64) f64 {
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to;
}

fn chebCoef(func: *const fn (f64) f64, min: f64, max: f64, coef: []f64) void {
    const n: f64 = @floatFromInt(coef.len);
    @memset(coef, 0.0);
    for (0..coef.len) |i| {
        const k = @as(f64, @floatFromInt(i)) + 0.5;
        // Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
        const node = @cos(pi * k / n);
        const f = func(mapper(node, -1, 1, min, max)) * 2 / n;
        for (coef, 0..) |*cj, j| {
            cj.* += f * @cos(pi * @as(f64, @floatFromInt(j)) * k / n);
        }
    }
}

fn chebApprox(x: f64, min: f64, max: f64, coef: []const f64) f64 {
    const x_mapped = mapper(x, min, max, -1, 1);
    if (coef.len == 0) return 0;
    if (coef.len == 1) return coef[0] / 2;

    var p0: f64 = 1.0; // T_0(x)
    var p1 = x_mapped; // T_1(x)
    var res = coef[0] / 2 + coef[1] * p1;

    const two_x = 2 * x_mapped;
    for (coef[2..]) |ci| {
        const p2 = two_x * p1 - p0;
        res += ci * p2;
        p0 = p1;
        p1 = p2;
    }
    return res;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const min = 0.0;
    const max = 1.0;
    var c: [10]f64 = undefined;
    chebCoef(testFunc, min, max, &c);

    try w.writeAll("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12\n");
    for (0..21) |i| {
        const x = mapper(@floatFromInt(i), 0.0, 20.0, min, max);
        const f = testFunc(x);
        const approx = chebApprox(x, min, max, &c);
        const check = if (@abs(approx - f) < 1e-12) "yes" else "no";
        try w.print("\t{d:.3} \t{d:.10} \t{d:.10} \t{s}\n", .{ x, f, approx, check });
    }
    try w.flush();
}
