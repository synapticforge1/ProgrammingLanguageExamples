// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
fn minstdShuffle(chars: []u8) void {
    var state: u64 = 1;
    var i: usize = chars.len - 1;
    while (i > 0) : (i -= 1) {
        state = state * 48271 % 2147483647;
        const j: usize = @intCast(state % (i + 1));
        std.mem.swap(u8, &chars[i], &chars[j]);
    }
}

fn encode(plaintext: []const u8, key: []const u8, out: []u8) []u8 {
    for (plaintext, 0..) |c, i| out[i] = key[std.mem.indexOfScalar(u8, PRINTABLE, c).?];
    return out[0..plaintext.len];
}

fn decode(ciphertext: []const u8, key: []const u8, out: []u8) []u8 {
    for (ciphertext, 0..) |c, i| out[i] = PRINTABLE[std.mem.indexOfScalar(u8, key, c).?];
    return out[0..ciphertext.len];
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var example_key: [PRINTABLE.len]u8 = undefined;
    @memcpy(&example_key, PRINTABLE);
    minstdShuffle(&example_key);

    const original = "A simple example.";
    var enc_buf: [64]u8 = undefined;
    var dec_buf: [64]u8 = undefined;
    const encoded = encode(original, &example_key, &enc_buf);
    const decoded = decode(encoded, &example_key, &dec_buf);

    try w.print("The original is: {s}\n", .{original});
    try w.print("Encoding it with the key: {s}\n", .{example_key});
    try w.print("Gives: {s}\n", .{encoded});
    try w.print("Decoding it by the same key gives: {s}\n", .{decoded});
    try w.flush();
}
