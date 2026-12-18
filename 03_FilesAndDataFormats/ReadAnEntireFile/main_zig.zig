// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;

    const file = try std.Io.Dir.cwd().openFile(io, "rsc/input.txt", .{});
    defer file.close(io);

    var file_reader = file.reader(io, &.{});
    const file_content = try file_reader.interface.readAlloc(allocator, try file_reader.getSize());
    defer allocator.free(file_content);

    try w.print("{s}\n", .{file_content});
    try w.flush();
}
