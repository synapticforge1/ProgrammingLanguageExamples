// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const PlayfairOption = enum { no_q, i_equals_j };

const Playfair = struct {
    pfo: PlayfairOption,
    table: [5][5]u8,

    fn init(keyword: []const u8, pfo: PlayfairOption) Playfair {
        var p = Playfair{ .pfo = pfo, .table = undefined };
        // Build table.
        var used: [26]bool = @splat(false);
        if (pfo == .no_q) {
            used[16] = true; // Q used
        } else {
            used[9] = true; // J used
        }
        const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        var k: usize = 0;
        var n: usize = 0; // cells filled
        // The keyword comes first, then the alphabet.
        while (n < 25) : (k += 1) {
            const raw = if (k < keyword.len) keyword[k] else alphabet[k - keyword.len];
            const c = std.ascii.toUpper(raw);
            if (c < 'A' or c > 'Z') continue;
            const d = c - 'A';
            if (!used[d]) {
                p.table[n / 5][n % 5] = c;
                used[d] = true;
                n += 1;
            }
        }
        return p;
    }

    // Returns the clean text (upper case letters, X between doubles, padded to even length).
    fn cleanText(self: Playfair, plain: []const u8, out: []u8) []u8 {
        var len: usize = 0;
        var prev: u8 = 0;
        for (plain) |raw| {
            var next = std.ascii.toUpper(raw);
            if (next < 'A' or next > 'Z' or (next == 'Q' and self.pfo == .no_q)) continue;
            if (next == 'J' and self.pfo == .i_equals_j) next = 'I';
            if (next == prev) {
                out[len] = 'X';
                len += 1;
            }
            out[len] = next;
            len += 1;
            prev = next;
        }
        if (len % 2 == 1) {
            // Dangling letter at end so add another letter to complete digram.
            out[len] = if (out[len - 1] != 'X') 'X' else 'Z';
            len += 1;
        }
        return out[0..len];
    }

    fn findChar(self: Playfair, c: u8) [2]usize {
        for (0..5) |i| {
            for (0..5) |j| {
                if (self.table[i][j] == c) return .{ i, j };
            }
        }
        return .{ 0, 0 };
    }

    fn encode(self: Playfair, plain: []const u8, out: []u8) []u8 {
        var clean_buf: [256]u8 = undefined;
        const clean = self.cleanText(plain, &clean_buf);
        var n: usize = 0;
        var i: usize = 0;
        while (i < clean.len) : (i += 2) {
            const p1 = self.findChar(clean[i]);
            const p2 = self.findChar(clean[i + 1]);
            const row1 = p1[0];
            const col1 = p1[1];
            const row2 = p2[0];
            const col2 = p2[1];
            if (row1 == row2) {
                out[n] = self.table[row1][(col1 + 1) % 5];
                out[n + 1] = self.table[row2][(col2 + 1) % 5];
            } else if (col1 == col2) {
                out[n] = self.table[(row1 + 1) % 5][col1];
                out[n + 1] = self.table[(row2 + 1) % 5][col2];
            } else {
                out[n] = self.table[row1][col2];
                out[n + 1] = self.table[row2][col1];
            }
            n += 2;
            if (i + 2 < clean.len) {
                out[n] = ' ';
                n += 1;
            }
        }
        return out[0..n];
    }

    fn decode(self: Playfair, cipher: []const u8, out: []u8) []u8 {
        var n: usize = 0;
        var i: usize = 0;
        // cipher includes spaces so we step over them.
        while (i < cipher.len) : (i += 3) {
            const p1 = self.findChar(cipher[i]);
            const p2 = self.findChar(cipher[i + 1]);
            const row1 = p1[0];
            const col1 = p1[1];
            const row2 = p2[0];
            const col2 = p2[1];
            if (row1 == row2) {
                out[n] = self.table[row1][(col1 + 4) % 5];
                out[n + 1] = self.table[row2][(col2 + 4) % 5];
            } else if (col1 == col2) {
                out[n] = self.table[(row1 + 4) % 5][col1];
                out[n + 1] = self.table[(row2 + 4) % 5][col2];
            } else {
                out[n] = self.table[row1][col2];
                out[n + 1] = self.table[row2][col1];
            }
            n += 2;
            if (i + 3 < cipher.len) {
                out[n] = ' ';
                n += 1;
            }
        }
        return out[0..n];
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // Fixed input (the task's example).
    const pf = Playfair.init("Playfair example", .i_equals_j); // J = I
    try w.print("The table to be used is :\n\n", .{});
    for (pf.table) |row| {
        for (row, 0..) |c, j| {
            if (j > 0) try w.writeByte(' ');
            try w.writeByte(c);
        }
        try w.writeByte('\n');
    }
    var enc_buf: [512]u8 = undefined;
    var dec_buf: [512]u8 = undefined;
    const encoded = pf.encode("Hide the gold in...the TREESTUMP!!!", &enc_buf);
    try w.print("\nEncoded text is : {s}\n", .{encoded});
    const decoded = pf.decode(encoded, &dec_buf);
    try w.print("Decoded text is : {s}\n", .{decoded});
    try w.flush();
}
