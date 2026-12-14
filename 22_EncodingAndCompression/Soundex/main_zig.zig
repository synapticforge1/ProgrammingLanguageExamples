// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// 0 = not coded (vowel, Y), -1 = H or W (does not separate equal codes), 1..6 = consonant group
fn getCode(c: u8) i8 {
    return switch (std.ascii.toUpper(c)) {
        'B', 'F', 'P', 'V' => 1,
        'C', 'G', 'J', 'K', 'Q', 'S', 'X', 'Z' => 2,
        'D', 'T' => 3,
        'L' => 4,
        'M', 'N' => 5,
        'R' => 6,
        'H', 'W' => -1,
        else => 0,
    };
}

fn soundex(s: []const u8, out: *[4]u8) void {
    out.* = "0000".*;
    out[0] = std.ascii.toUpper(s[0]);
    var prev = getCode(s[0]);
    var count: usize = 1;
    for (s[1..]) |ch| {
        if (count == 4) break;
        const curr = getCode(ch);
        if (curr > 0 and curr != prev) {
            out[count] = '0' + @as(u8, @intCast(curr));
            count += 1;
        }
        if (curr != -1) prev = curr;
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const pairs = [_][2][]const u8{
        .{ "Ashcraft", "A261" }, .{ "Ashcroft", "A261" }, .{ "Gauss", "G200" }, .{ "Ghosh", "G200" },
        .{ "Hilbert", "H416" }, .{ "Heilbronn", "H416" }, .{ "Lee", "L000" }, .{ "Lloyd", "L300" },
        .{ "Moses", "M220" }, .{ "Pfister", "P236" }, .{ "Robert", "R163" }, .{ "Rupert", "R163" },
        .{ "Rubin", "R150" }, .{ "Tymczak", "T522" }, .{ "Soundex", "S532" }, .{ "Example", "E251" },
    };
    for (pairs) |p| {
        var code: [4]u8 = undefined;
        soundex(p[0], &code);
        try w.print("{s:<9} -> {s} -> {}\n", .{ p[0], p[1], std.mem.eql(u8, &code, p[1]) });
    }
    try w.flush();
}
