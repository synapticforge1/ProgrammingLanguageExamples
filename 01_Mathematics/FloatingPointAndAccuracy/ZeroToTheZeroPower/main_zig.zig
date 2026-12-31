// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses std.math.pow; a Decimal base returns an error on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
const std = @import("std");

fn decimalPow(base: f64, exponent: i32) ![]const u8 {
    if (base == 0.0 and exponent == 0) return error.InvalidOperation;
    return "0";
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const label = [6][]const u8{ "0", "0.0", "0", "0", "-0.0", "-0.0" };
    const decimal = [6]bool{ false, false, true, false, false, true };
    const neg_zero: f64 = -0.0;
    const value = [6]f64{ 0.0, 0.0, 0.0, 0.0, neg_zero, neg_zero };
    for (0..6) |i| {
        for (0..6) |j| {
            var tmp: [32]u8 = undefined;
            const ans: []const u8 = if (decimal[i])
                decimalPow(value[i], @intFromFloat(value[j])) catch "<Exception raised>"
            else
                try std.fmt.bufPrint(&tmp, "{d:.1}", .{std.math.pow(f64, value[i], value[j])});
            try w.print("{s:>5} ** {s:<5} =   {s}\n", .{ label[i], label[j], ans });
        }
    }
    try w.flush();
}
