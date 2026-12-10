// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
const std = @import("std");
const Sha256 = std.crypto.hash.sha2.Sha256;

fn mine(text: []const u8, difficulty: []const u8, start_nonce: u64, step_by: u64, limit: u64) ?u64 {
    var nonce = start_nonce;
    var buf: [64]u8 = undefined;
    while (nonce < limit) : (nonce += step_by) {
        // Create the input string: "Rosetta code" + nonce
        const input = std.fmt.bufPrint(&buf, "{s}{d}", .{ text, nonce }) catch unreachable;

        // Double SHA-256: the second hash is of the raw bytes of the first
        var first_pass: [Sha256.digest_length]u8 = undefined;
        Sha256.hash(input, &first_pass, .{});
        var final_hash: [Sha256.digest_length]u8 = undefined;
        Sha256.hash(&first_pass, &final_hash, .{});

        const hex = std.fmt.bytesToHex(final_hash, .lower);
        if (std.mem.startsWith(u8, &hex, difficulty)) return nonce;
    }
    return null;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const text = "Rosetta code";
    const difficulty = "000000";
    const range_limit: u64 = 13000000;

    // PASS 1: EVEN
    try w.print("Starting PASS 1: Even numbers only...\n", .{});
    if (mine(text, difficulty, 0, 2, range_limit)) |n| {
        try w.print("Success! Found in Even Pass. Nonce: {d}\n", .{n});
        try w.flush();
        return;
    }

    // PASS 2: ODD
    try w.print("Even Pass failed. Starting PASS 2: Odd numbers only...\n", .{});
    if (mine(text, difficulty, 1, 2, range_limit)) |n| {
        try w.print("Success! Found in Odd Pass. Nonce: {d}\n", .{n});
        try w.flush();
        return;
    }

    try w.print("No hash found within the range 0-{d}\n", .{range_limit});
    try w.flush();
}
