// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
const std = @import("std");
const Sha1 = std.crypto.hash.Sha1;

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
fn sha1Xor(data: []const u8, key: []const u8, out: []u8) void {
    var mask: [20]u8 = undefined;
    Sha1.hash(key, &mask, .{});
    for (data, 0..) |b, i| out[i] = b ^ mask[i % 20];
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const text = "Default Secret Message";
    const key = "standard-key";
    var enc: [text.len]u8 = undefined;
    var dec: [text.len]u8 = undefined;
    sha1Xor(text, key, &enc);
    sha1Xor(&enc, key, &dec);

    try w.print("Message:   {s}\n", .{text});
    try w.print("Encrypted: {x}\n", .{&enc});
    try w.print("Decrypted: {s}\n", .{&dec});
    try w.flush();
}
