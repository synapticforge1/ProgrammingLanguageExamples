// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// @round sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
const std = @import("std");

fn pow10(n: i32) f64 {
    return std.math.pow(f64, 10, @floatFromInt(n));
}

fn sciround(value: f64, sigfigs: i32) f64 {
    if (value == 0) return 0;
    const sign: f64 = if (value < 0) -1 else 1;
    const abs_value = @abs(value);
    const exponent: i32 = @intFromFloat(@floor(@log10(abs_value) + 1));
    const sigfigp1 = @as(i64, @intFromFloat(@trunc(abs_value * pow10(sigfigs - exponent + 1)))) -
        @as(i64, @intFromFloat(@trunc(abs_value * pow10(sigfigs - exponent)))) * 10;
    const sigfig = @as(i64, @intFromFloat(@trunc(abs_value * pow10(sigfigs - exponent)))) -
        @as(i64, @intFromFloat(@trunc(abs_value * pow10(sigfigs - exponent - 1)))) * 10;
    const wholenumber = if (sigfigp1 == 5 and @mod(sigfig, 2) == 0)
        @floor(abs_value * pow10(sigfigs - exponent))
    else
        @round(abs_value * pow10(sigfigs - exponent));
    return sign * wholenumber / pow10(sigfigs - exponent);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const digt = 10;
    const numerators = [_]f64{
        1,     2,     3,     4,     5,     6,     7,     8,     9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006,
    };
    for (numerators) |num| {
        try w.print("{}\n", .{sciround(num / 9.0, digt)});
        if (num <= 18) try w.print("{}\n", .{sciround(num / 7.0, digt)});
    }
    try w.flush();
}
