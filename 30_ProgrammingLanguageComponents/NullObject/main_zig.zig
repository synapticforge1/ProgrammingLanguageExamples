// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    // In Zig, an optional (?i32) holds null.
    const x: ?i32 = null;
    if (x == null) {
        try w.print("x is None\n", .{});
    } else {
        try w.print("x is not None\n", .{});
    }
    try w.flush();
}
