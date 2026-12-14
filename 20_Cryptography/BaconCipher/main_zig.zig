// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 and the shared test data. See ATTRIBUTION.md.
// The page's 24-letter alphabet (i=j, u=v) is replaced by 26 letters counted in binary plus the space code
// 11100, so the plaintext decodes exactly; the page's second cipher (CipherII) and its test text are dropped.
const std = @import("std");
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;

const Bacon = struct {
    b_alphabet: [27][5]u8,

    fn init() Bacon {
        var b: Bacon = undefined;
        for (0..26) |x| {
            for (0..5) |j| {
                b.b_alphabet[x][4 - j] = if ((x >> @intCast(j)) & 1 == 1) '1' else '0';
            }
        }
        b.b_alphabet[26] = "11100".*; // ' ' denotes any non-letter
        return b;
    }

    fn encode(self: *const Bacon, allocator: Allocator, txt: []const u8) ![]u8 {
        var result: ArrayList(u8) = .empty;
        for (txt) |c| {
            const z = std.ascii.toLower(c);
            if (z < 'a' or z > 'z') {
                try result.appendSlice(allocator, &self.b_alphabet[26]);
            } else {
                try result.appendSlice(allocator, &self.b_alphabet[z - 'a']);
            }
        }
        return result.toOwnedSlice(allocator);
    }

    fn decode(self: *const Bacon, allocator: Allocator, txt: []const u8) ![]u8 {
        var result: ArrayList(u8) = .empty;
        var len = txt.len;
        while (len % 5 != 0) len -= 1;
        var i: usize = 0;
        while (i < len) : (i += 5) {
            const substr = txt[i .. i + 5];
            for (self.b_alphabet, 0..) |code, k| {
                if (std.mem.eql(u8, &code, substr)) {
                    try result.append(allocator, if (k == 26) ' ' else @as(u8, 'a') + @as(u8, @intCast(k)));
                    break;
                }
            }
        }
        return result.toOwnedSlice(allocator);
    }
};

const CipherI = struct {
    b: Bacon,

    fn init() CipherI {
        return .{ .b = Bacon.init() };
    }

    fn encode(self: *const CipherI, allocator: Allocator, txt: []const u8, d: []const u8) ![]u8 {
        const encoded = try self.b.encode(allocator, txt);
        defer allocator.free(encoded);
        var result: ArrayList(u8) = .empty;
        var r: usize = 0;
        for (encoded) |c| {
            var t = std.ascii.toLower(d[r]);
            while (t < 'a' or t > 'z') {
                try result.append(allocator, t);
                r += 1;
                t = std.ascii.toLower(d[r]);
            }
            r += 1;
            try result.append(allocator, if (c == '1') t - 32 else t);
        }
        return result.toOwnedSlice(allocator);
    }

    fn decode(self: *const CipherI, allocator: Allocator, txt: []const u8) ![]u8 {
        var binary: ArrayList(u8) = .empty;
        defer binary.deinit(allocator);
        for (txt) |c| {
            if (std.ascii.isLower(c)) {
                try binary.append(allocator, '0');
            } else if (std.ascii.isUpper(c)) {
                try binary.append(allocator, '1');
            }
        }
        return self.b.decode(allocator, binary.items);
    }
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const c1 = CipherI.init();
    const s = "the quick brown fox jumps over the lazy dog";
    const message = "bacon's cipher is a method of steganography created by francis bacon. " ++
        "this task is to implement a program for encryption and decryption of " ++
        "plaintext using the simple alphabet of the baconian cipher or some " ++
        "other kind of representation of this alphabet (make anything signify anything). " ++
        "the baconian alphabet may optionally be extended to encode all lower " ++
        "case characters individually and/or adding a few punctuation characters " ++
        "such as the space.";

    const h1 = try c1.encode(allocator, s, message);
    defer allocator.free(h1);
    const d1 = try c1.decode(allocator, h1);
    defer allocator.free(d1);

    try w.print("Cipher text ->\n{s}\n\nHidden text ->\n{s}\n", .{ h1, d1 });
    try w.flush();
}
