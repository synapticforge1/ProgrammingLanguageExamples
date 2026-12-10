// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Decode a UTF-8 string into code points; returns the count.
fn decode(s: []const u8, out: []u21) !usize {
    var n: usize = 0;
    var it = (try std.unicode.Utf8View.init(s)).iterator();
    while (it.nextCodepoint()) |cp| : (n += 1) out[n] = cp;
    return n;
}

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
fn wordle(answer: []const u21, guess: []const u21, result: []u8) void {
    var copy: [64]u21 = undefined;
    const n = guess.len;
    @memcpy(copy[0..n], answer[0..n]);
    for (0..n) |i| {
        result[i] = 0;
        if (guess[i] == copy[i]) {
            copy[i] = 0;
            result[i] = 2;
        }
    }
    for (0..n) |i| {
        if (result[i] == 2) continue;
        for (0..n) |j| {
            if (copy[j] == guess[i]) {
                copy[j] = 0;
                result[i] = 1;
                break;
            }
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const names = [_][]const u8{ "gray", "amber", "green" };
    const pairs = [_][2][]const u8{
        .{ "ALLOW", "LOLLY" },
        .{ "CHANT", "LATTE" },
        .{ "ROBIN", "ALERT" },
        .{ "ROBIN", "SONIC" },
        .{ "ROBIN", "ROBIN" },
        .{ "BULLY", "LOLLY" },
        .{ "ADAPT", "SÅLÅD" },
        .{ "Ukraine", "Ukraíne" },
        .{ "BBAAB", "BBBBBAA" },
        .{ "BBAABBB", "AABBBAA" },
    };
    try w.print("Target -> Guess -> Scores\n\n", .{});
    for (pairs) |pair| {
        var a: [64]u21 = undefined;
        var g: [64]u21 = undefined;
        var res: [64]u8 = undefined;
        const na = try decode(pair[0], &a);
        const ng = try decode(pair[1], &g);
        if (na != 5) {
            try w.print("{s}: Expected 5 character target.\n", .{pair[0]});
        } else if (ng != 5) {
            try w.print("{s}: Expected 5 character guess.\n", .{pair[1]});
        } else {
            wordle(a[0..5], g[0..5], &res);
            try w.print("{s} -> {s} -> [", .{ pair[0], pair[1] });
            for (0..5) |j| {
                if (j > 0) try w.print(", ", .{});
                try w.print("{d}", .{res[j]});
            }
            try w.print("] ->", .{});
            for (0..5) |j| try w.print(" {s}", .{names[res[j]]});
            try w.print("\n", .{});
        }
    }
    try w.flush();
}
