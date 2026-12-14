// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn toSeq(x: u64, out: *[10]u8) usize {
    var i: usize = 9;
    while (i > 0) : (i -= 1) {
        if (x & (@as(u64, 127) << @intCast(i * 7)) != 0) break;
    }
    var j: usize = 0;
    while (j <= i) : (j += 1) {
        out[j] = @as(u8, @intCast((x >> @intCast((i - j) * 7)) & 127)) | 128;
    }
    out[i] ^= 128;
    return i + 1;
}

fn fromSeq(seq: []const u8) u64 {
    var r: u64 = 0;
    for (seq) |b| {
        r = (r << 7) | (b & 127);
        if (b & 128 == 0) break;
    }
    return r;
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
fn putOctet(w: *std.Io.Writer, b: u8, first: bool) !void {
    if (!first) try w.writeByte('_');
    try w.print("{b:0>8}", .{b});
}

fn binLen(x: u64) usize {
    var n: usize = 1;
    while (n < 8 and (x >> @intCast(8 * n)) != 0) n += 1;
    return n;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const xs = [_]u64{ 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff };
    for (xs) |x| {
        var s: [10]u8 = undefined;
        const n = toSeq(x, &s);

        var bb: [40]u8 = undefined;
        var bw: std.Io.Writer = .fixed(&bb);
        const bn = binLen(x);
        var i: usize = bn;
        while (i > 0) {
            i -= 1;
            try putOctet(&bw, @intCast((x >> @intCast(8 * i)) & 255), i == bn - 1);
        }

        var vb: [60]u8 = undefined;
        var vw: std.Io.Writer = .fixed(&vb);
        // Most significant group first, continuation flag set on all but the first octet.
        for (s[0..n], 0..) |b, k| {
            try putOctet(&vw, (b & 127) | (if (k > 0) @as(u8, 128) else 0), k == 0);
        }

        try w.print("int: {d: >7} bin: {s: >26} vlq: {s: >35} vlq->int: {d: >7}\n", .{ x, bw.buffered(), vw.buffered(), fromSeq(s[0..n]) });
    }
    try w.flush();
}
