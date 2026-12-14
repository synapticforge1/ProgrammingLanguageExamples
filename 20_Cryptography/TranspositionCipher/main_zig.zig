// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
const std = @import("std");

fn encryptTransposition(allocator: std.mem.Allocator, key: usize, message: []const u8) ![]u8 {
    var clean: std.ArrayList(u8) = .empty;
    defer clean.deinit(allocator);
    for (message) |c| {
        if (c != ' ') try clean.append(allocator, c);
    }
    const rows = (clean.items.len + key - 1) / key;
    while (clean.items.len < rows * key) try clean.append(allocator, 'X');
    var out = try allocator.alloc(u8, clean.items.len);
    var k: usize = 0;
    for (0..key) |col| {
        for (0..rows) |row| {
            out[k] = clean.items[col + row * key];
            k += 1;
        }
    }
    return out;
}

fn decryptTransposition(allocator: std.mem.Allocator, key: usize, ciphertext: []const u8) ![]u8 {
    const rows = (ciphertext.len + key - 1) / key;
    var grid = try allocator.alloc(u8, ciphertext.len);
    var idx: usize = 0;
    for (0..key) |col| {
        for (0..rows) |row| {
            const index = col + row * key;
            if (idx < ciphertext.len) {
                grid[index] = ciphertext[idx];
                idx += 1;
            }
        }
    }
    return grid;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const allocator = init.arena.allocator();

    const key: usize = 4;
    const original = "MEETMEATTHEPARK";
    const encrypted = try encryptTransposition(allocator, key, original);
    const decrypted = try decryptTransposition(allocator, key, encrypted);
    try w.print("Key:       {d}\n", .{key});
    try w.print("Original:  {s}\n", .{original});
    try w.print("Encrypted: {s}\n", .{encrypted});
    try w.print("Decrypted: {s}\n", .{decrypted});
    try w.flush();
}
