// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_java.java (Rosetta Code has no Zig solution); uses std.crypto's SHA-256. Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const Sha256 = std.crypto.hash.sha2.Sha256;

const block_size = 1024;
const Digest = [Sha256.digest_length]u8;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    const data = try std.Io.Dir.cwd().readFileAlloc(io, "rsc/title.png", gpa, .limited(1 << 26));
    defer gpa.free(data);

    var digests: std.ArrayList(Digest) = .empty;
    defer digests.deinit(gpa);
    var pos: usize = 0;
    while (pos < data.len) {
        const n = @min(block_size, data.len - pos);
        var d: Digest = undefined;
        Sha256.hash(data[pos .. pos + n], &d, .{});
        try digests.append(gpa, d);
        pos += n;
    }
    if (digests.items.len == 0) return;

    var length = digests.items.len;
    while (length > 1) {
        var j: usize = 0;
        var i: usize = 0;
        while (i < length) : ({
            i += 2;
            j += 1;
        }) {
            if (i + 1 < length) {
                var pair: [2 * Sha256.digest_length]u8 = undefined;
                @memcpy(pair[0..32], &digests.items[i]);
                @memcpy(pair[32..64], &digests.items[i + 1]);
                Sha256.hash(&pair, &digests.items[j], .{});
            } else {
                digests.items[j] = digests.items[i];
            }
        }
        length = j;
    }

    var buf: [256]u8 = undefined;
    var stdout_wr = std.Io.File.stdout().writer(io, &buf);
    try stdout_wr.interface.print("{x}\n", .{&digests.items[0]});
    try stdout_wr.interface.flush();
}
