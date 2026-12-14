// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Transliterated from main_ts.ts (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Zig's standard library has no Unicode character names.
const Entry = struct { cp: u21, name: []const u8 };
const entries = [_]Entry{
    .{ .cp = 0x0041, .name = "LATIN CAPITAL LETTER A" },
    .{ .cp = 0x00F6, .name = "LATIN SMALL LETTER O WITH DIAERESIS" },
    .{ .cp = 0x0416, .name = "CYRILLIC CAPITAL LETTER ZHE" },
    .{ .cp = 0x20AC, .name = "EURO SIGN" },
    .{ .cp = 0x1D11E, .name = "MUSICAL SYMBOL G CLEF" },
};

fn pad(w: *std.Io.Writer, count: usize) !void {
    var i: usize = 0;
    while (i < count) : (i += 1) try w.writeByte(' ');
}

pub fn main(init: std.process.Init) !void {
    _ = init.gpa;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.writeAll("Char  Name                                 Unicode  UTF-8         Decoded\n");
    for (entries) |e| {
        var bytes: [4]u8 = undefined;
        const len = try std.unicode.utf8Encode(e.cp, &bytes);
        const decoded = try std.unicode.utf8Decode(bytes[0..len]);
        var out: [4]u8 = undefined;
        const olen = try std.unicode.utf8Encode(decoded, &out);

        try w.writeAll(bytes[0..len]);
        try pad(w, (if (e.cp <= 0xFFFF) @as(usize, 4) else 5) - 1);
        try w.print("  {s}", .{e.name});
        try pad(w, 35 - e.name.len);
        try w.print("  U+{X:0>5}  ", .{e.cp});

        var hexlen: usize = 0;
        for (bytes[0..len], 0..) |b, i| {
            if (i > 0) {
                try w.writeByte(' ');
                hexlen += 1;
            }
            try w.print("{X:0>2}", .{b});
            hexlen += 2;
        }
        try pad(w, (if (decoded <= 0xFFFF) @as(usize, 12) else 11) - hexlen);
        try w.writeAll("  ");
        try w.writeAll(out[0..olen]);
        try w.writeByte('\n');
    }
    try w.flush();
}
