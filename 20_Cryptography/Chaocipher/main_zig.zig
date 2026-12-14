// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const lalpha0 = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
const ralpha0 = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
const msg = "WELLDONEISBETTERTHANWELLSAID";

// permu: the suffix from num moves to the front, the prefix follows unchanged.
fn permu(alp: *[26]u8, num: usize) void {
    var t: [26]u8 = undefined;
    @memcpy(t[0 .. 26 - num], alp[num..26]);
    @memcpy(t[26 - num .. 26], alp[0..num]);
    alp.* = t;
}

fn scramble(l: *[26]u8, r: *[26]u8) void {
    var nl: [26]u8 = undefined;
    nl[0] = l[0];
    @memcpy(nl[1..13], l[2..14]);
    nl[13] = l[1];
    @memcpy(nl[14..26], l[14..26]);
    var nr: [26]u8 = undefined;
    @memcpy(nr[0..2], r[1..3]);
    @memcpy(nr[2..13], r[4..15]);
    nr[13] = r[3];
    @memcpy(nr[14..25], r[15..26]);
    nr[25] = r[0];
    l.* = nl;
    r.* = nr;
}

fn doChao(w: *std.Io.Writer, text: []const u8, enc: bool, show: bool, out: []u8) !void {
    var l: [26]u8 = lalpha0.*;
    var r: [26]u8 = ralpha0.*;
    if (show) {
        try w.print("======================================================\n", .{});
        try w.print("          left:                     right: \n", .{});
        try w.print("======================================================\n", .{});
        try w.print("{s} {s}\n\n", .{ l, r });
    }
    for (text, 0..) |ch, i| {
        if (enc) {
            const n = std.mem.indexOfScalar(u8, &r, ch).?;
            permu(&l, n);
            permu(&r, n);
            out[i] = l[0];
        } else {
            const n = std.mem.indexOfScalar(u8, &l, ch).?;
            permu(&r, n);
            permu(&l, n);
            out[i] = r[0];
        }
        scramble(&l, &r);
        if (show) try w.print("{s} {s}\n", .{ l, r });
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var cipher: [msg.len]u8 = undefined;
    var plain: [msg.len]u8 = undefined;
    try w.print("L: {s}\nR: {s}\nI: {s}\n", .{ lalpha0, ralpha0, msg });
    try doChao(w, msg, true, false, &cipher);
    try w.print("O: {s}\n\n", .{cipher});
    var scratch: [msg.len]u8 = undefined;
    try doChao(w, msg, true, true, &scratch);
    try doChao(w, &cipher, false, false, &plain);
    try w.print("\nD: {s}\n", .{plain});
    try w.flush();
}
