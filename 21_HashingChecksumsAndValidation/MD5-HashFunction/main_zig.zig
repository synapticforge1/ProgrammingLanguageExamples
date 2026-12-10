// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Written for this collection from the task description, using std.crypto (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const input = "Hello, World!";
    var digest: [std.crypto.hash.Md5.digest_length]u8 = undefined;
    std.crypto.hash.Md5.hash(input, &digest, .{});

    try w.print("Original Text: {s}\n", .{input});
    try w.print("MD5 Hash:      {x}\n", .{&digest});
    try w.flush();
}
