// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const K = 7.8e9;
const n0 = 27.0;
const actual = [_]f64{
    27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
    61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
    4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
    31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
    69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
    80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
    95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
    133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
    271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
    656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652,
};

fn f(r: f64) f64 {
    var sq: f64 = 0;
    for (actual, 0..) |count, i| {
        const eri = @exp(r * @as(f64, @floatFromInt(i)));
        const guess = (n0 * eri) / (1 + n0 * (eri - 1) / K);
        const diff = guess - count;
        sq += diff * diff;
    }
    return sq;
}

fn solve(comptime func: fn (f64) f64, start: f64, epsilon: f64) f64 {
    var guess = start;
    var delta: f64 = if (guess != 0) guess else 1;
    var f0 = func(guess);
    var factor: f64 = 2;
    while (delta > epsilon and guess != guess - delta) : (delta *= factor) {
        var nf = func(guess - delta);
        if (nf < f0) {
            f0 = nf;
            guess -= delta;
        } else {
            nf = func(guess + delta);
            if (nf < f0) {
                f0 = nf;
                guess += delta;
            } else {
                factor = 0.5;
            }
        }
    }
    return guess;
}

// the variance of the residuals, f(r) / (len - 1), divided by the sum of the squared slopes d guess / d r
fn covariance(r: f64) f64 {
    var slopes: f64 = 0;
    for (0..actual.len) |i| {
        const t: f64 = @floatFromInt(i);
        const eri = @exp(r * t);
        const denom = 1 + n0 * (eri - 1) / K;
        const slope = n0 * t * eri * (1 - n0 / K) / (denom * denom);
        slopes += slope * slope;
    }
    return f(r) / (actual.len - 1) / slopes;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const r = solve(f, 0.5, 0);
    const R0 = @exp(12 * r);

    // Note (Zig): {e} writes e-8 where C and Python write e-08, so the zero is added.
    var text: [32]u8 = undefined;
    const cov = try std.fmt.bufPrint(&text, "{e:.3}", .{covariance(r)});
    const e = std.mem.indexOfScalar(u8, cov, 'e').?;
    try w.print("The r for the world Covid-19 data is: [{d:.8}] , with covariance of [[{s}e-0{s}]]\n", .{ r, cov[0..e], cov[e + 2 ..] });
    try w.print("The calculated R0 is then [{d:.7}]\n", .{R0});
    try w.flush();
}
