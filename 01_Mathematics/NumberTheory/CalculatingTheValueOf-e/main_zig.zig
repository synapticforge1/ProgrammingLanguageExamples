// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer) and the shared output: it keeps the continued fraction loop, and prints only the last convergent as a double (e = [2; 1, 2, 1, 1, 4, ...]) and std.math.e, each rounded to 14 significant digits (D74). See ATTRIBUTION.md.
const std = @import("std");

// rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    var s: f64 = 1.0;
    while (x * s < 1.0e13) s *= 10.0;
    while (x * s >= 1.0e14) s /= 10.0;
    const v = x * s;
    var n = @floor(v);
    const d = v - n;
    if (d > 0.5 or (d == 0.5 and @mod(n, 2.0) == 1.0)) n += 1.0;
    return n / s;
}

pub fn main(init: std.process.Init) !void {
    var obuf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const stdout = &fw.interface;

    var n: u32 = 0;
    var state: u2 = 0;
    var p0: u64 = 0;
    var q0: u64 = 1;
    var p1: u64 = 1;
    var q1: u64 = 0;
    var best: f64 = 0;
    while (true) {
        var a: u64 = undefined;
        switch (state) {
            0 => {
                a = 2;
                state = 1;
            },
            1 => {
                a = 1;
                state = 2;
            },
            2 => {
                n += 2;
                a = n;
                state = 3;
            },
            3 => {
                a = 1;
                state = 1;
            },
        }
        const ov1 = @mulWithOverflow(a, p1);
        if (ov1[1] != 0) break;
        const ov2 = @addWithOverflow(ov1[0], p0);
        if (ov2[1] != 0) break;
        const ov3 = @mulWithOverflow(a, q1);
        if (ov3[1] != 0) break;
        const ov4 = @addWithOverflow(ov3[0], q0);
        if (ov4[1] != 0) break;
        const p2 = ov2[0];
        const q2 = ov4[0];

        best = @as(f64, @floatFromInt(p2)) / @as(f64, @floatFromInt(q2));
        p0 = p1;
        p1 = p2;
        q0 = q1;
        q1 = q2;
    }
    try stdout.print("Computed e = {d}\n", .{r14(best)});
    try stdout.print("Real e = {d}\n", .{r14(std.math.e)});
    try stdout.flush();
}
