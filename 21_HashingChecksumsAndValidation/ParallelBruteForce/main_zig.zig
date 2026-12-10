// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Uses std.crypto's SHA-256 and one std.Thread per first letter.
const std = @import("std");
const Sha256 = std.crypto.hash.sha2.Sha256;

const hashes = [3][]const u8{
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
};

// found[i] is the password for hash i; each slot is written by one thread only.
var found: [3][5]u8 = undefined;
var have: [3]bool = .{ false, false, false };

fn worker(first: u8, targets: *const [3][32]u8) void {
    var pw: [5]u8 = .{ first, 'a', 'a', 'a', 'a' };
    var digest: [32]u8 = undefined;
    var a: u8 = 'a';
    while (a <= 'z') : (a += 1) {
        pw[1] = a;
        var b: u8 = 'a';
        while (b <= 'z') : (b += 1) {
            pw[2] = b;
            var c: u8 = 'a';
            while (c <= 'z') : (c += 1) {
                pw[3] = c;
                var d: u8 = 'a';
                while (d <= 'z') : (d += 1) {
                    pw[4] = d;
                    Sha256.hash(&pw, &digest, .{});
                    for (targets, 0..) |t, i| {
                        if (std.mem.eql(u8, &digest, &t)) {
                            found[i] = pw;
                            have[i] = true;
                        }
                    }
                }
            }
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var targets: [3][32]u8 = undefined;
    for (hashes, 0..) |h, i| _ = try std.fmt.hexToBytes(&targets[i], h);

    var threads: [26]std.Thread = undefined;
    for (&threads, 0..) |*t, i| {
        t.* = try std.Thread.spawn(.{}, worker, .{ @as(u8, 'a') + @as(u8, @intCast(i)), &targets });
    }
    for (threads) |t| t.join();

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    // Print in the task's hash order, not in the order the threads finish.
    for (hashes, 0..) |h, i| {
        if (have[i]) try w.print("{s} => {s}\n", .{ &found[i], h });
    }
    try w.flush();
}
