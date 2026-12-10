// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (new stdout API). See ATTRIBUTION.md.
const std = @import("std");
const num = f64;

pub fn perm(n: num, k: num) num {
    var result: num = 1;
    var i: num = 0;
    while (i < k) : (i += 1) {
        result *= n - i;
    }
    return result;
}

pub fn comb(n: num, k: num) num {
    return perm(n, k) / perm(k, k);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const stdout = &fw.interface;

    const p: num = 12;
    const c: num = 60;
    var j: num = 1;
    var k: num = 10;

    while (j < p) : (j += 1) {
        try stdout.print("P({d:.1},{d:.1}) = {d}\n", .{ p, j, @as(i64, @intFromFloat(@floor(perm(p, j)))) });
    }

    while (k < c) : (k += 10) {
        try stdout.print("C({d:.1},{d:.1}) = {d}\n", .{ c, k, @as(i64, @intFromFloat(@floor(comb(c, k)))) });
    }
    try stdout.flush();
}
