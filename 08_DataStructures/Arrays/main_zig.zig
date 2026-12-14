// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 and the shared test data. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [64]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const stdout = &fw.interface;
    const allocator = init.gpa;

    // ArrayLists are initialized in the heap
    var array: std.ArrayList(i32) = .empty;
    defer array.deinit(allocator);

    // pushing elements to an ArrayList
    try array.append(allocator, 1);
    try array.append(allocator, 3);

    // assign to an element, then retrieve it
    array.items[0] = 2;
    try stdout.print("{d}\n", .{array.items[0]});
    try stdout.flush();
}
