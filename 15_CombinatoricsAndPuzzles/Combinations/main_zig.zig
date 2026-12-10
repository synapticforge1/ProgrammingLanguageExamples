// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

var w: *std.Io.Writer = undefined;

fn comb(pool: u6, need: u6, chosen: u64, at: u6) !void {
    if (pool < need + at) return; // not enough bits left
    if (need == 0) {
        var first = true;
        var i: u6 = 0;
        while (i < pool) : (i += 1) {
            if (chosen & (@as(u64, 1) << i) != 0) {
                if (!first) try w.print(" ", .{});
                try w.print("{d}", .{i});
                first = false;
            }
        }
        try w.print("\n", .{});
        return;
    }
    // if we choose the current item, "or" (|) the bit to mark it so.
    try comb(pool, need - 1, chosen | (@as(u64, 1) << at), at + 1);
    try comb(pool, need, chosen, at + 1); // or don't choose it, go to next
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    w = &fw.interface;
    try comb(5, 3, 0, 0);
    try w.flush();
}
