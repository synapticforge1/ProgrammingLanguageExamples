// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no big-integer library in std, so this uses Zig's arbitrary-width integer type u192 (n is 143 bits) and
// writes the one operation that needs more room, modular multiplication, as double-and-add (every sum stays below 2^144).
const std = @import("std");

const Big = u192;

fn mulmod(a: Big, b: Big, n: Big) Big {
    var r: Big = 0;
    var i: usize = 192;
    while (i > 0) {
        i -= 1;
        r = r + r;
        if (r >= n) r -= n;
        if ((b >> @intCast(i)) & 1 == 1) {
            r = r + a;
            if (r >= n) r -= n;
        }
    }
    return r;
}

fn powmod(base_in: Big, exp_in: Big, n: Big) Big {
    var base = base_in;
    var exp = exp_in;
    var result: Big = 1;
    while (exp != 0) {
        if (exp & 1 == 1) result = mulmod(result, base, n);
        base = mulmod(base, base, n);
        exp >>= 1;
    }
    return result;
}

fn parseDec(s: []const u8) Big {
    var r: Big = 0;
    for (s) |c| r = r * 10 + (c - '0');
    return r;
}

fn show(w: *std.Io.Writer, label: []const u8, value: []const u8) !void {
    try w.print("{s}", .{label});
    var i: usize = label.len;
    while (i < 24) : (i += 1) try w.writeByte(' ');
    try w.print(" {s}\n", .{value});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const n = parseDec("9516311845790656153499716760847001433441357"); // p*q = modulus
    const e = parseDec("65537");
    const d = parseDec("5617843187844953170308463622230283376298685");
    var tmp: [64]u8 = undefined;

    const message = "Rosetta Code!";
    try show(w, "message", message);

    var hex: [64]u8 = undefined;
    var hl: usize = 0;
    hex[hl] = 'b';
    hex[hl + 1] = '\'';
    hl += 2;
    var pt: Big = 0;
    for (message) |c| {
        const h = try std.fmt.bufPrint(hex[hl..], "{x:0>2}", .{c});
        hl += h.len;
        pt = pt * 256 + c;
    }
    hex[hl] = '\'';
    hl += 1;
    try show(w, "hex data", hex[0..hl]);

    try show(w, "plain text integer", try std.fmt.bufPrint(&tmp, "{d}", .{pt}));
    if (pt > n) return error.PlainTextTooLarge;

    const ct = powmod(pt, e, n);
    try show(w, "encrypted text integer", try std.fmt.bufPrint(&tmp, "{d}", .{ct}));

    var dt = powmod(ct, d, n);
    try show(w, "decrypted text integer", try std.fmt.bufPrint(&tmp, "{d}", .{dt}));

    var text: [32]u8 = undefined;
    var len: usize = 0;
    while (dt != 0) : (dt >>= 8) {
        text[len] = @intCast(dt & 0xff);
        len += 1;
    }
    std.mem.reverse(u8, text[0..len]);
    try show(w, "message", text[0..len]);
    try w.flush();
}
