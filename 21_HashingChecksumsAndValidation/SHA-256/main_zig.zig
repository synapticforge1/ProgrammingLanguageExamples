// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");
const Sha256 = std.crypto.hash.sha2.Sha256;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const message = "Rosetta code";
    var buf: [256]u8 = undefined;
    var stdout_wr = std.Io.File.stdout().writer(io, &buf);

    var out: [Sha256.digest_length]u8 = undefined;
    Sha256.hash(message, &out, .{});
    try stdout_wr.interface.print("{x}\n", .{&out});
    try stdout_wr.interface.flush();
}
