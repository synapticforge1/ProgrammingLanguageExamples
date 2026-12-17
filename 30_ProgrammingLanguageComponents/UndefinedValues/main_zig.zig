// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has an "undefined" value that must never be read; an optional (?T) is the testable "no value".
const std = @import("std");

const Value = union(enum) { str: []const u8, int: i32 };

fn check(w: *std.Io.Writer, name: ?Value, which: []const u8) !void {
    if (name == null) try w.print("name is undefined at {s} check\n", .{which});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var name: ?Value = null;
    try check(w, name, "first");
    name = .{ .str = "Chocolate" };
    try check(w, name, "second");
    name = null;
    try check(w, name, "third");
    name = .{ .int = 42 };
    try check(w, name, "fourth");
    try w.print("Done\n", .{});
    try w.flush();
}
