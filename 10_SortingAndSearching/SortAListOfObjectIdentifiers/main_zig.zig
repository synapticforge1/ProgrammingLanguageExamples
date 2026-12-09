// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn parseField(s: []const u8, pos: *usize) u64 {
    var v: u64 = 0;
    while (pos.* < s.len and s[pos.*] != '.') : (pos.* += 1) v = v * 10 + (s[pos.*] - '0');
    return v;
}

// lexicographic order on the dot-separated numeric fields
fn lessThan(_: void, a: []const u8, b: []const u8) bool {
    var i: usize = 0;
    var j: usize = 0;
    while (i < a.len and j < b.len) {
        const x = parseField(a, &i);
        const y = parseField(b, &j);
        if (x != y) return x < y;
        i += 1; // skip '.'
        j += 1;
    }
    return i >= a.len and j < b.len; // a is a proper prefix of b
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var oids = [_][]const u8{
        "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
        "1.3.6.1.4.1.11.2.17.5.2.0.79",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
        "1.3.6.1.4.1.11150.3.4.0.1",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
        "1.3.6.1.4.1.11150.3.4.0",
    };
    std.mem.sort([]const u8, &oids, {}, lessThan);
    for (oids) |s| try w.print("{s}\n", .{s});
    try w.flush();
}
