// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no variadic functions (outside C interop): printAll takes a slice, and the first call passes an array literal.
const std = @import("std");

fn printAll(w: *std.Io.Writer, things: []const []const u8) !void {
    for (things) |x| {
        try w.print("{s}\n", .{x});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try printAll(w, &.{ "Mary", "had", "a", "little", "lamb" });
    const args = [_][]const u8{ "Rosetta", "Code", "Is", "Awesome!" };
    try printAll(w, &args);
    try w.flush();
}
