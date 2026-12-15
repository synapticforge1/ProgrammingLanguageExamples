// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");

fn isAlpha(c: u8) bool {
    return std.ascii.isAlphabetic(c);
}

fn swapcase(buf: []u8, s: []const u8) []u8 {
    for (s, 0..) |c, i| {
        buf[i] = if (std.ascii.isUpper(c)) std.ascii.toLower(c) else std.ascii.toUpper(c);
    }
    return buf[0..s.len];
}

fn capitalize(buf: []u8, s: []const u8) []u8 {
    for (s, 0..) |c, i| {
        buf[i] = if (i == 0) std.ascii.toUpper(c) else std.ascii.toLower(c);
    }
    return buf[0..s.len];
}

// like Python's str.title(): a letter after a non-letter starts a word
fn title(buf: []u8, s: []const u8) []u8 {
    var prev_alpha = false;
    for (s, 0..) |c, i| {
        const a = isAlpha(c);
        buf[i] = if (a) (if (prev_alpha) std.ascii.toLower(c) else std.ascii.toUpper(c)) else c;
        prev_alpha = a;
    }
    return buf[0..s.len];
}

// like Python's string.capwords(): capitalize each space-separated word
fn capwords(buf: []u8, s: []const u8) []u8 {
    var start = true;
    for (s, 0..) |c, i| {
        if (c == ' ') {
            buf[i] = c;
            start = true;
        } else {
            buf[i] = if (start) std.ascii.toUpper(c) else std.ascii.toLower(c);
            start = false;
        }
    }
    return buf[0..s.len];
}

pub fn main(init: std.process.Init) !void {
    var obuf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;

    const string = "alphaBETA";
    var lower: [string.len]u8 = undefined;
    var upper: [string.len]u8 = undefined;
    for (string, &lower, &upper) |char, *lo, *up| {
        lo.* = std.ascii.toLower(char);
        up.* = std.ascii.toUpper(char);
    }
    var buf: [64]u8 = undefined;
    try w.print("{s}\n", .{upper});
    try w.print("{s}\n", .{lower});
    try w.print("{s}\n", .{swapcase(&buf, string)});
    try w.print("{s}\n", .{capitalize(&buf, "fOo bAR")});
    try w.print("{s}\n", .{title(&buf, "fOo bAR")});
    try w.print("{s}\n", .{capwords(&buf, "fOo bAR")});
    try w.print("{s}\n", .{title(&buf, "foo's bar")});
    try w.print("{s}\n", .{capwords(&buf, "foo's bar")});
    try w.flush();
}
