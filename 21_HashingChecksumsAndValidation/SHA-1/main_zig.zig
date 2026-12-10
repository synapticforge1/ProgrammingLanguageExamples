// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");
const Sha1 = std.crypto.hash.Sha1;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const message = "Ars longa, vita brevis";
    var stdout_wr = std.Io.File.stdout().writer(io, &.{});

    var out: [Sha1.digest_length]u8 = undefined;
    Sha1.hash(message, &out, .{});
    try stdout_wr.interface.print("{x}\n", .{&out});
}
