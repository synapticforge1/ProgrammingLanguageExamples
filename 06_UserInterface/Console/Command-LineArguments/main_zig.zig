// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var stdout_wr = std.Io.File.stdout().writer(init.io, &.{});
    const stdout = &stdout_wr.interface;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    for (args[1..], 0..) |arg, i| {
        try stdout.print("argument #{d} is {s}\n", .{ i, arg });
    }
}
