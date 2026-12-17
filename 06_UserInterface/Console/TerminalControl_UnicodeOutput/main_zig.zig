// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var loc: []const u8 = "";
    for ([_][]const u8{ "LC_ALL", "LC_CTYPE", "LANG" }) |name| {
        if (init.environ_map.get(name)) |v| {
            if (v.len > 0) {
                loc = v;
                break;
            }
        }
    }
    var found = false;
    var i: usize = 0;
    while (i + 3 <= loc.len) : (i += 1) {
        if (std.ascii.eqlIgnoreCase(loc[i .. i + 3], "UTF")) found = true;
    }
    if (!found) std.debug.print("Unicode support is not announced by the locale.\n", .{});

    var buf: [64]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll("\xe2\x96\xb3\n");
    try w.flush();
}
