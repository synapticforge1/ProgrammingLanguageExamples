// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
const std = @import("std");

fn nthRoot(precision: u32, n: f64, x: f64) f64 {
    var a = x / n;
    const threshold = 1.0 / std.math.pow(f64, 10.0, @floatFromInt(precision));
    while (true) {
        // Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        const b = (1.0 / n) * ((n - 1.0) * a + x / std.math.pow(f64, a, n - 1.0));
        if (@abs(a - b) < threshold) return b;
        a = b;
    }
}

// Note (Zig 0.17): {d:.30} fills up with zeros after the shortest form of a double, so the digits are worked out with 64-bit integers.
/// The exact value of x (1 <= x < 2^53) rounded to the given number of decimals (1 or more), a tie going to the even digit.
fn fixed(buf: []u8, x: f64, places: usize) ![]const u8 {
    const one: u64 = 1 << 52; // the fraction of such a double is a whole number of 1/2^52
    var whole: u64 = @trunc(x);
    var frac: u64 = @trunc((x - @as(f64, @floatFromInt(whole))) * @as(f64, @floatFromInt(one)));
    var digits: [64]u8 = undefined;
    for (digits[0..places]) |*d| {
        frac *= 10;
        d.* = @as(u8, '0') + @as(u8, @intCast(frac / one));
        frac %= one;
    }
    if (frac > one / 2 or (frac == one / 2 and digits[places - 1] % 2 == 1)) {
        var i = places;
        while (i > 0 and digits[i - 1] == '9') : (i -= 1) digits[i - 1] = '0';
        if (i > 0) digits[i - 1] += 1 else whole += 1;
    }
    return std.fmt.bufPrint(buf, "{d}.{s}", .{ whole, digits[0..places] });
}

fn rootName(buf: []u8, n: u32) ![]const u8 {
    return switch (n) {
        1 => "identity",
        2 => "square root",
        3 => "cube root",
        else => std.fmt.bufPrint(buf, "{d}th root", .{n}),
    };
}

fn printNthRootTable(w: *std.Io.Writer, header: []const u8, inputs: []const [3]u32) !void {
    try w.print("{s}\n", .{header});
    try w.splatByteAll('-', 50);
    try w.writeAll("\n");
    for (inputs) |t| {
        const precision, const n, const x = t;
        var name_buf: [32]u8 = undefined;
        var desc_buf: [80]u8 = undefined;
        var num_buf: [96]u8 = undefined;
        const desc = try std.fmt.bufPrint(&desc_buf, "{s} of {d} at precision {d}", .{ try rootName(&name_buf, n), x, precision });
        const result = nthRoot(precision, @floatFromInt(n), @floatFromInt(x));
        try w.print("{s:<40} -> {s}\n", .{ desc, try fixed(&num_buf, result, precision) });
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try printNthRootTable(w, "Nth Root:", &.{ .{ 10, 5, 34 }, .{ 20, 10, 42 }, .{ 30, 2, 5 } });
    try w.flush();
}
