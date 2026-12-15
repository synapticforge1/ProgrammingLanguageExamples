// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// replacement for the nth occurrence (1-based) of a character; 0 means keep it
const Rule = struct { ch: u8, n: usize, rep: u8 };
const rules = [_]Rule{
    .{ .ch = 'a', .n = 1, .rep = 'A' },
    .{ .ch = 'a', .n = 2, .rep = 'B' },
    .{ .ch = 'a', .n = 4, .rep = 'C' },
    .{ .ch = 'a', .n = 5, .rep = 'D' },
    .{ .ch = 'b', .n = 1, .rep = 'E' },
    .{ .ch = 'r', .n = 2, .rep = 'F' },
};

fn trString(old: []const u8, out: []u8) void {
    var seen: [256]usize = @splat(0);
    for (old, 0..) |c, k| {
        seen[c] += 1;
        const i = seen[c];
        out[k] = c;
        for (rules) |r| {
            if (r.ch == c and r.n == i) out[k] = r.rep;
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const old = "abracadabra";
    var out: [old.len]u8 = undefined;
    trString(old, &out);
    try w.print("{s} -> {s}\n", .{ old, out });
    try w.flush();
}
