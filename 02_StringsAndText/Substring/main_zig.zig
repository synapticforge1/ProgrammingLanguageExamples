// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const s = "abcdefgh";
    const n: usize = 2;
    const m: usize = 3;
    // starting from n=2 characters in and m=3 in length;
    try w.print("{s}\n", .{s[n - 1 .. n + m - 1]});
    // starting from n characters in, up to the end of the string;
    try w.print("{s}\n", .{s[n - 1 ..]});
    // whole string minus last character;
    try w.print("{s}\n", .{s[0 .. s.len - 1]});
    // starting from a known character 'd' within the string and of m length;
    var indx = std.mem.indexOfScalar(u8, s, 'd').?;
    try w.print("{s}\n", .{s[indx .. indx + m]});
    // starting from a known substring "cd" within the string and of m length.
    indx = std.mem.indexOf(u8, s, "cd").?;
    try w.print("{s}\n", .{s[indx .. indx + m]});
    try w.flush();
}
