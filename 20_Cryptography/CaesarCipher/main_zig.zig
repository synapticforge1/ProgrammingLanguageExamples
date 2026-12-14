// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io output, key as u8). See ATTRIBUTION.md.
const std = @import("std");

pub fn rot(txt: []u8, key: u8) void {
    for (txt, 0..txt.len) |c, i| {
        if (std.ascii.isLower(c)) {
            txt[i] = (c - 'a' + key) % 26 + 'a';
        } else if (std.ascii.isUpper(c)) {
            txt[i] = (c - 'A' + key) % 26 + 'A';
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const stdout = &fw.interface;

    // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
    var hi = "HI".*;
    rot(&hi, 2);
    try stdout.print("{s}\n", .{hi});
    hi = "HI".*;
    rot(&hi, 20);
    try stdout.print("{s}\n", .{hi});

    const key = 11;
    var txt = "The quick brown fox jumped over the lazy dogs".*;

    try stdout.print("{s}\n", .{txt});
    rot(&txt, key);
    try stdout.print("{s}\n", .{txt});
    rot(&txt, 26 - key);
    try stdout.print("{s}\n", .{txt});
    try stdout.flush();
}
