// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Cleanup is a defer; returning from main early runs it (std.process.exit would skip it), so the line after never prints.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var problem = true;
    _ = &problem;
    defer w.flush() catch {};
    defer w.print("Cleanup: exit handler ran\n", .{}) catch {};
    try w.print("The program is running\n", .{});
    if (problem) {
        try w.print("A problem occurred: exiting early with status 0\n", .{});
        return;
    }
    try w.print("This line won't be printed\n", .{});
}
