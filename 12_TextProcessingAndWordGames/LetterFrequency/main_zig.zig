// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const data = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/unixdict.txt", init.gpa, .unlimited);
    defer init.gpa.free(data);

    var frequency: [26]u32 = @splat(0);
    for (data) |ch| {
        if ('a' <= ch and ch <= 'z') {
            frequency[ch - 'a'] += 1;
        } else if ('A' <= ch and ch <= 'Z') {
            frequency[ch - 'A'] += 1;
        }
    }

    for (frequency, 0..) |n, i| {
        try w.print("{c}={d}\n", .{ @as(u8, @intCast(i)) + 'a', n });
    }
    try w.flush();
}
