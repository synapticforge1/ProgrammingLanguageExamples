// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (new stdout writer, unmanaged ArrayList) and the shared test data. See ATTRIBUTION.md.
const std = @import("std");
const Allocator = std.mem.Allocator;

const Vigenere = enum {
    encode,
    decode,
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const key = "VIGENERECIPHER";
    const text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!";

    const encoded = try vigenere(allocator, text, key, .encode);
    defer allocator.free(encoded);
    const decoded = try vigenere(allocator, encoded, key, .decode);
    defer allocator.free(decoded);

    try w.print("{s}\n", .{text});
    try w.print("Encrypted: {s}\n", .{encoded});
    try w.print("Decrypted: {s}\n", .{decoded});
    try w.flush();
}

/// Caller owns the returned slice memory.
fn vigenere(allocator: Allocator, text: []const u8, key: []const u8, mode: Vigenere) Allocator.Error![]u8 {
    var dynamic_string: std.ArrayList(u8) = .empty;
    errdefer dynamic_string.deinit(allocator);

    var key_index: usize = 0;
    for (text) |letter| {
        const c = if (std.ascii.isLower(letter)) std.ascii.toUpper(letter) else letter;
        if (std.ascii.isUpper(c)) {
            const k = key[key_index];
            const n = switch (mode) {
                .encode => ((c - 'A') + (k - 'A')),
                .decode => 26 + c - k,
            };
            try dynamic_string.append(allocator, n % 26 + 'A'); // A-Z
            key_index += 1;
            key_index %= key.len;
        }
    }
    return dynamic_string.toOwnedSlice(allocator);
}
