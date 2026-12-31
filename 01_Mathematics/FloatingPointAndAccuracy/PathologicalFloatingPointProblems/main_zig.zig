// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
const std = @import("std");

const CAP = 1200;

// unsigned big integer: decimal digits, least significant first, no leading zeros (len 0 is zero)
const Big = struct {
    len: usize = 0,
    d: [CAP]u8 = std.mem.zeroes([CAP]u8),

    fn of(v0: u64) Big {
        var a = Big{};
        var v = v0;
        while (v > 0) {
            a.d[a.len] = @intCast(v % 10);
            a.len += 1;
            v /= 10;
        }
        return a;
    }

    fn fromStr(s: []const u8) Big {
        var a = Big{};
        a.len = s.len;
        for (s, 0..) |ch, i| a.d[s.len - 1 - i] = ch - '0';
        a.trim();
        return a;
    }

    fn pow10(s: usize) Big {
        var a = Big{};
        a.len = s + 1;
        a.d[s] = 1;
        return a;
    }

    fn trim(a: *Big) void {
        while (a.len > 0 and a.d[a.len - 1] == 0) a.len -= 1;
    }

    fn mulSmall(a: *Big, k: u64) void {
        var carry: u64 = 0;
        for (0..a.len) |i| {
            const v = @as(u64, a.d[i]) * k + carry;
            a.d[i] = @intCast(v % 10);
            carry = v / 10;
        }
        while (carry > 0) {
            a.d[a.len] = @intCast(carry % 10);
            a.len += 1;
            carry /= 10;
        }
    }

    fn cmp(a: *const Big, b: *const Big) i32 {
        if (a.len != b.len) return if (a.len < b.len) -1 else 1;
        var i = a.len;
        while (i > 0) {
            i -= 1;
            if (a.d[i] != b.d[i]) return if (a.d[i] < b.d[i]) -1 else 1;
        }
        return 0;
    }

    fn add(a: *Big, b: *const Big) void {
        const n = @max(a.len, b.len);
        var carry: u8 = 0;
        for (0..n) |i| {
            const v = (if (i < a.len) a.d[i] else 0) + (if (i < b.len) b.d[i] else 0) + carry;
            a.d[i] = v % 10;
            carry = v / 10;
        }
        a.len = n;
        if (carry != 0) {
            a.d[a.len] = carry;
            a.len += 1;
        }
    }

    // a -= b, requires a >= b
    fn sub(a: *Big, b: *const Big) void {
        var borrow: i32 = 0;
        for (0..a.len) |i| {
            const v: i32 = @as(i32, a.d[i]) - (if (i < b.len) @as(i32, b.d[i]) else 0) - borrow;
            borrow = if (v < 0) 1 else 0;
            a.d[i] = @intCast(if (v < 0) v + 10 else v);
        }
        a.trim();
    }

    // drops the k lowest digits
    fn shr(a: *Big, k: usize) void {
        if (k >= a.len) {
            a.len = 0;
            return;
        }
        std.mem.copyForwards(u8, a.d[0 .. a.len - k], a.d[k..a.len]);
        for (a.len - k..a.len) |i| a.d[i] = 0;
        a.len -= k;
    }
};

// num / den with 16 decimals, half up (num, den > 0), written to out
fn div16(num: *const Big, den: *const Big, out: []u8) []const u8 {
    var r = num.*;
    var q0: u32 = 0;
    while (r.cmp(den) >= 0) {
        r.sub(den);
        q0 += 1;
    }
    var f: [17]u8 = undefined;
    for (0..17) |i| {
        r.mulSmall(10);
        var d: u8 = 0;
        while (r.cmp(den) >= 0) {
            r.sub(den);
            d += 1;
        }
        f[i] = d;
    }
    if (f[16] >= 5) {
        var i: i32 = 15;
        while (i >= 0 and f[@intCast(i)] == 9) : (i -= 1) f[@intCast(i)] = 0;
        if (i >= 0) f[@intCast(i)] += 1 else q0 += 1;
    }
    const head = std.fmt.bufPrint(out, "{d}.", .{q0}) catch unreachable;
    var n = head.len;
    for (0..16) |i| {
        out[n] = '0' + f[i];
        n += 1;
    }
    return out[0..n];
}

fn pathologicalSeries(w: *std.Io.Writer) !void {
    // v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
    // (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
    var m: [101]Big = undefined;
    m[2] = Big.of(8);
    m[3] = Big.of(148);
    m[4] = Big.of(1388);
    var k: usize = 4;
    while (k < 100) : (k += 1) {
        var t = m[k - 2];
        t.mulSmall(3000);
        m[k + 1] = m[k];
        m[k + 1].mulSmall(111);
        m[k + 1].add(&t);
        t = m[k - 1];
        t.mulSmall(1130);
        m[k + 1].sub(&t);
    }
    const shown = [_]usize{ 3, 4, 5, 6, 7, 8, 20, 30, 50, 100 };
    var out: [64]u8 = undefined;
    for (shown) |n| {
        try w.print("{d:>4} -> {s}\n", .{ n, div16(&m[n], &m[n - 1], &out) });
    }
    try w.print("\n", .{});
}

const E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";

// value = m / 10^s, rounded to 500 significant digits, half to even
fn round500(m: *Big, s: *usize) void {
    if (m.len <= 500) return;
    const k = m.len - 500;
    var c: i32 = undefined;
    if (m.d[k - 1] != 5) {
        c = if (m.d[k - 1] > 5) 1 else -1;
    } else {
        c = 0;
        for (0..k - 1) |i| {
            if (m.d[i] != 0) c = 1;
        }
    }
    m.shr(k);
    s.* -= k;
    if (c > 0 or (c == 0 and (m.d[0] & 1) == 1)) {
        const one = Big.of(1);
        m.add(&one);
        if (m.len > 500) {
            m.shr(1);
            s.* -= 1;
        }
    }
}

// the balance after the given years as 16-decimal text
fn balance(years: u32, out: []u8) []const u8 {
    var digits: [600]u8 = undefined;
    var n: usize = 0;
    for (E) |ch| {
        if (ch != '.') {
            digits[n] = ch;
            n += 1;
        }
    }
    var s: usize = n - 1;
    var neg = false;
    var m = Big.fromStr(digits[0..n]);
    var p = Big.pow10(s);
    m.sub(&p);
    round500(&m, &s);
    var year: u32 = 1;
    while (year <= years) : (year += 1) {
        m.mulSmall(year);
        round500(&m, &s);
        p = Big.pow10(s);
        if (!neg) {
            if (m.cmp(&p) >= 0) {
                m.sub(&p);
            } else {
                p.sub(&m);
                m = p;
                neg = true;
            }
        } else {
            m.add(&p);
        }
        round500(&m, &s);
    }
    // 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
    const round_up = s - 17 < m.len and m.d[s - 17] >= 5;
    m.shr(s - 16);
    if (round_up) {
        const one = Big.of(1);
        m.add(&one);
    }
    var len: usize = 0;
    if (neg and m.len > 0) {
        out[len] = '-';
        len += 1;
    }
    const total = @max(m.len, 17);
    var i = total;
    while (i > 0) {
        i -= 1;
        out[len] = '0' + (if (i < m.len) m.d[i] else 0);
        len += 1;
        if (i == 16) {
            out[len] = '.';
            len += 1;
        }
    }
    return out[0..len];
}

fn chaoticBankSociety(w: *std.Io.Writer) !void {
    var out: [700]u8 = undefined;
    try w.print("Bank balance after 25 years =  {s}\n\n", .{balance(25, &out)});
    var year: u32 = 200;
    while (year <= 255) : (year += 5) {
        try w.print("{d} -> {s}\n", .{ year, balance(year, &out) });
    }
    try w.print("\n", .{});
}

fn siegfriedRump(w: *std.Io.Writer) !void {
    // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
    // pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
    const a: u64 = 77617;
    const b: u64 = 33096;
    var pos = Big.of(1335 * (b / 4));
    for (0..5) |_| pos.mulSmall(b);
    var t = Big.of(11 * (b / 2));
    for (0..7) |_| t.mulSmall(b);
    pos.add(&t);
    t = Big.of(11);
    for (0..4) |_| t.mulSmall(a);
    for (0..2) |_| t.mulSmall(b);
    pos.add(&t);
    var neg = Big.of(1); // b^6
    for (0..6) |_| neg.mulSmall(b);
    t = Big.of(121);
    for (0..4) |_| t.mulSmall(b);
    neg.add(&t);
    t = Big.of(2);
    neg.add(&t);
    neg.mulSmall(a);
    neg.mulSmall(a);
    // r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
    neg.sub(&pos);
    neg.mulSmall(2 * b);
    var av = Big.of(a);
    const den = Big.of(2 * b);
    var out: [64]u8 = undefined;
    if (neg.cmp(&av) >= 0) {
        neg.sub(&av);
        try w.print("rump(77617, 33096) =  -{s}\n", .{div16(&neg, &den, &out)});
    } else {
        av.sub(&neg);
        try w.print("rump(77617, 33096) =  {s}\n", .{div16(&av, &den, &out)});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try pathologicalSeries(w);
    try chaoticBankSociety(w);
    try siegfriedRump(w);
    try w.flush();
}
