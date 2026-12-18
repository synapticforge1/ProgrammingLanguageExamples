// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Park-Miller "minstd" generator, the same in every language: state starts at 1.
var state: u64 = 1;

fn irand(n: u64) u64 {
    state = state * 48271 % 2147483647;
    return state % n;
}

fn oneOfN(n: u64) usize {
    var r: usize = 0;
    var i: u64 = 1;
    while (i < n) : (i += 1) {
        if (irand(i + 1) == 0) r = @intCast(i);
    }
    return r;
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var bins = std.mem.zeroes([10]u32);
    var t: u32 = 0;
    while (t < 1000000) : (t += 1) bins[oneOfN(10)] += 1;
    try w.print("[", .{});
    for (bins, 0..) |b, i| try w.print("{s}{d}", .{ if (i == 0) "" else ", ", b });
    try w.print("]\n", .{});
    try w.flush();
}
