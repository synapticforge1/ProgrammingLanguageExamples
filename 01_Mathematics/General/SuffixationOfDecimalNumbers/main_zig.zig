// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const suffixes = [_][]const u8{ "", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol" };

/// digits < 0: not given; the result is written into out.
fn suffize(out: []u8, input: []const u8, digits: i32, base: u32) ![]const u8 {
    const exponent_distance: u32 = if (base == 2) 10 else 3;
    var clean: [128]u8 = undefined;
    var n: usize = 0;
    for (input) |c| {
        if (c != ',' and c != ' ') {
            clean[n] = c;
            n += 1;
        }
    }
    var rest: []const u8 = clean[0..n];
    var sign: []const u8 = "";
    if (rest[0] == '+' or rest[0] == '-') {
        sign = rest[0..1];
        rest = rest[1..];
    }
    var value = @abs(try std.fmt.parseFloat(f64, rest));
    const fbase: f64 = @floatFromInt(base);

    var suffix_index: usize = 0;
    if (base == 10 and value >= 1e100) {
        suffix_index = 13;
        value /= 1e100;
    } else if (value > 1) {
        const magnitude = @floor(@log(value) / @log(fbase));
        const idx: i64 = @intFromFloat(@floor(magnitude / @as(f64, @floatFromInt(exponent_distance))));
        suffix_index = @intCast(@min(idx, 12));
        value /= std.math.pow(f64, fbase, @floatFromInt(exponent_distance * suffix_index));
    }

    var nbuf: [64]u8 = undefined;
    var num_str: []const u8 = undefined;
    if (digits >= 0) {
        num_str = try std.fmt.bufPrint(&nbuf, "{d:.[1]}", .{ value, @as(usize, @intCast(digits)) });
    } else {
        num_str = try std.fmt.bufPrint(&nbuf, "{d:.3}", .{value});
        num_str = std.mem.trimEnd(u8, num_str, "0");
        num_str = std.mem.trimEnd(u8, num_str, ".");
    }
    return std.fmt.bufPrint(out, "{s}{s}{s}{s}", .{ sign, num_str, suffixes[suffix_index], if (base == 2) "i" else "" });
}

const Test = struct { num: []const u8, digits: i32, base: u32 }; // digits -1 and base 0: not given

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const tests = [_]Test{
        .{ .num = "87,654,321", .digits = -1, .base = 0 },
        .{ .num = "-998,877,665,544,332,211,000", .digits = 3, .base = 0 },
        .{ .num = "+112,233", .digits = 0, .base = 0 },
        .{ .num = "16,777,216", .digits = 1, .base = 0 },
        .{ .num = "456,789,100,000,000", .digits = 2, .base = 0 },
        .{ .num = "456,789,100,000,000", .digits = 2, .base = 10 },
        .{ .num = "456,789,100,000,000", .digits = 5, .base = 2 },
        .{ .num = "456,789,100,000.000e+00", .digits = 0, .base = 10 },
        .{ .num = "+16777216", .digits = -1, .base = 2 },
        .{ .num = "1.2e101", .digits = -1, .base = 0 },
    };
    for (tests) |t| {
        try w.print("{s}", .{t.num});
        if (t.digits >= 0 or t.base != 0) {
            if (t.digits >= 0) try w.print(" {d}", .{t.digits}) else try w.print(" None", .{});
        }
        if (t.base != 0) try w.print(" {d}", .{t.base});
        var out: [160]u8 = undefined;
        const r = try suffize(&out, t.num, t.digits, if (t.base == 0) 10 else t.base);
        try w.print(" : {s}\n", .{r});
    }
    try w.flush();
}
