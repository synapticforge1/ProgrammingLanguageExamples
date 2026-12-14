// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn isUnreserved(c: u8) bool {
    return std.ascii.isAlphanumeric(c);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const hex = "0123456789ABCDEF";
    const urls = [_][]const u8{ "http://foo bar/", "Hello, World! ~-._*'()+ é€" };
    for (urls) |url| {
        for (url) |c| {
            if (isUnreserved(c)) {
                try w.writeByte(c);
            } else {
                try w.writeByte('%');
                try w.writeByte(hex[c >> 4]);
                try w.writeByte(hex[c & 15]);
            }
        }
        try w.writeByte('\n');
    }
    try w.flush();
}
