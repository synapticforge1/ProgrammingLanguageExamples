// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const coeff = [5]u64{ 604800, 86400, 3600, 60, 1 };
const units = [5][]const u8{ "wk", "d", "hr", "min", "sec" };

fn secondsToString(w: *std.Io.Writer, seconds_in: u64) !void {
    var seconds = seconds_in;
    var first = true;
    for (coeff, units) |c, unit| {
        const value = seconds / c;
        seconds = seconds % c;
        if (value != 0) {
            if (!first) try w.writeAll(", ");
            try w.print("{d} {s}", .{ value, unit });
            first = false;
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    for ([3]u64{ 7259, 86400, 6000000 }) |s| {
        try w.print("{d:>7} sec = ", .{s});
        try secondsToString(w, s);
        try w.writeAll("\n");
    }
    try w.flush();
}
