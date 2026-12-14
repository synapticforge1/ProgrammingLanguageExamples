// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn hexval(c: u8) ?u8 {
    return switch (c) {
        '0'...'9' => c - '0',
        'a'...'f' => c - 'a' + 10,
        'A'...'F' => c - 'A' + 10,
        else => null,
    };
}

fn decode(allocator: std.mem.Allocator, s: []const u8) ![]u8 {
    var out: std.ArrayList(u8) = .empty;
    var i: usize = 0;
    while (i < s.len) : (i += 1) {
        var c = s[i];
        if (c == '+') {
            c = ' ';
        } else if (c == '%') {
            if (i + 2 >= s.len) return error.BadString;
            const h = hexval(s[i + 1]) orelse return error.BadString;
            const l = hexval(s[i + 2]) orelse return error.BadString;
            c = h * 16 + l;
            i += 2;
        }
        try out.append(allocator, c);
    }
    return out.toOwnedSlice(allocator);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    for ([_][]const u8{ "http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35" }) |s| {
        const decoded = try decode(init.gpa, s);
        try w.print("{s}\n", .{decoded});
    }
    try w.flush();
}
