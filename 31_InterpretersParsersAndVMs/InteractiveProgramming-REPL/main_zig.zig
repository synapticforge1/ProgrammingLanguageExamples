// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
const std = @import("std");

fn f(buf: []u8, a: []const u8, b: []const u8, sep: []const u8) ![]u8 {
    return std.fmt.bufPrint(buf, "{s}{s}{s}{s}", .{ a, sep, sep, b });
}

pub fn main(init: std.process.Init) !void {
    var out: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &out);
    const w = &fw.interface;
    var buf: [64]u8 = undefined;
    try w.print("{s}\n", .{try f(&buf, "Rosetta", "Code", ":")});
    try w.flush();
}
