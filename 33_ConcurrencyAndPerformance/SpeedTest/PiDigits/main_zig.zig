// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
const std = @import("std");

const billion = 1_000_000_000;

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
fn oneDigitAtATime(gpa: std.mem.Allocator, n: u32) ![]u8 {
    const passes = n + 10;
    const rest = try gpa.alloc(u32, passes * 10 / 3 + 10);
    defer gpa.free(rest);
    @memset(rest, 2);
    const digits = try gpa.alloc(u8, passes);
    for (0..passes) |done| {
        var carry: u32 = 0;
        var i: u32 = @intCast(rest.len - 1);
        while (i > 0) : (i -= 1) {
            const number = rest[i] * 10 + carry;
            rest[i] = number % (2 * i + 1);
            carry = number / (2 * i + 1) * i;
        }
        const number = rest[0] * 10 + carry;
        var digit: u8 = @intCast(number / 10);
        rest[0] = number % 10;
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if (digit == 10) {
            digit = 0;
            var last = done - 1;
            while (digits[last] == '9') : (last -= 1) digits[last] = '0';
            digits[last] += 1;
        }
        digits[done] = '0' + digit;
    }
    return digits;
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
fn nineDigitsAtATime(gpa: std.mem.Allocator, n: u32) ![]u8 {
    const passes = (n + 7) / 9 + 1;
    const rest = try gpa.alloc(u32, passes * 30 + 10);
    defer gpa.free(rest);
    @memset(rest, 2);
    const groups = try gpa.alloc(u64, passes);
    defer gpa.free(groups);
    for (0..passes) |done| {
        var carry: u64 = 0;
        var i: u64 = (passes - done) * 30 + 9;
        while (i > 0) : (i -= 1) {
            const number = @as(u64, rest[i]) * billion + carry;
            const whole = number / (2 * i + 1);
            rest[i] = @intCast(number - whole * (2 * i + 1));
            carry = whole * i;
        }
        if (done == 0) {
            carry += 2 * billion; // the first group is 3141592653
        } else if (carry >= billion) {
            carry -= billion;
            var last = done - 1;
            while (groups[last] == billion - 1) : (last -= 1) groups[last] = 0;
            groups[last] += 1;
        }
        groups[done] = carry;
    }
    const digits = try gpa.alloc(u8, 9 * passes + 1);
    var w: std.Io.Writer = .fixed(digits);
    for (groups) |group| try w.print("{d:0>9}", .{group});
    return digits;
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
const Mpz = extern struct { allocated: c_int, size: c_int, limbs: ?*anyopaque };
extern fn __gmpz_init(x: *Mpz) void;
extern fn __gmpz_clear(x: *Mpz) void;
extern fn __gmpz_import(x: *Mpz, count: usize, order: c_int, size: usize, endian: c_int, nails: usize, from: *const u64) void;
extern fn __gmpz_mul(x: *Mpz, a: *const Mpz, b: *const Mpz) void;
extern fn __gmpz_addmul(x: *Mpz, a: *const Mpz, b: *const Mpz) void;
extern fn __gmpz_submul(x: *Mpz, a: *const Mpz, b: *const Mpz) void;
extern fn __gmpz_ui_pow_ui(x: *Mpz, base: c_ulong, exponent: c_ulong) void;
extern fn __gmpz_sqrt(x: *Mpz, a: *const Mpz) void;
extern fn __gmpz_tdiv_q(x: *Mpz, a: *const Mpz, b: *const Mpz) void;
extern fn __gmpz_get_str(text: [*]u8, base: c_int, x: *const Mpz) [*:0]u8;

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
fn set(number: *Mpz, value: u64) void {
    __gmpz_import(number, 1, -1, 8, 0, 0, &value);
}

fn big(value: u64) Mpz {
    var number: Mpz = undefined;
    __gmpz_init(&number);
    set(&number, value);
    return number;
}

const Sum = struct {
    p: Mpz,
    q: Mpz,
    t: Mpz,

    fn deinit(s: *Sum) void {
        __gmpz_clear(&s.p);
        __gmpz_clear(&s.q);
        __gmpz_clear(&s.t);
    }
};

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
fn addTerms(a: u64, b: u64) Sum {
    if (b - a <= 32) {
        var s: Sum = .{ .p = big(1), .q = big(1), .t = big(0) };
        var factor = big(0);
        defer __gmpz_clear(&factor);
        for (a..b) |k| {
            if (k > 0) {
                set(&factor, (6 * k - 5) * (2 * k - 1) * (6 * k - 1));
                __gmpz_mul(&s.p, &s.p, &factor);
                for ([_]u64{ k * k * k, 10939058860032000 }) |value| {
                    set(&factor, value);
                    __gmpz_mul(&s.q, &s.q, &factor);
                    __gmpz_mul(&s.t, &s.t, &factor);
                }
            }
            set(&factor, 545140134 * k + 13591409);
            if (k % 2 == 1) __gmpz_submul(&s.t, &s.p, &factor) else __gmpz_addmul(&s.t, &s.p, &factor);
        }
        return s;
    }
    const middle = (a + b) / 2;
    var s = addTerms(a, middle);
    var right = addTerms(middle, b);
    defer right.deinit();
    __gmpz_mul(&s.t, &s.t, &right.q);
    __gmpz_addmul(&s.t, &s.p, &right.t);
    __gmpz_mul(&s.p, &s.p, &right.p);
    __gmpz_mul(&s.q, &s.q, &right.q);
    return s;
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
fn allAtOnce(gpa: std.mem.Allocator, n: u32) ![]u8 {
    var s = addTerms(0, n / 14 + 2);
    defer s.deinit();
    var root = big(0);
    defer __gmpz_clear(&root);
    var factor = big(10005);
    defer __gmpz_clear(&factor);
    __gmpz_ui_pow_ui(&root, 10, 2 * n + 10);
    __gmpz_mul(&root, &root, &factor);
    __gmpz_sqrt(&root, &root); // has 6 digits more than needed
    __gmpz_mul(&s.q, &s.q, &root);
    set(&factor, 426880);
    __gmpz_mul(&s.q, &s.q, &factor);
    set(&factor, 1_000_000);
    __gmpz_mul(&s.t, &s.t, &factor);
    __gmpz_tdiv_q(&s.q, &s.q, &s.t);
    const digits = try gpa.alloc(u8, n + 2);
    _ = __gmpz_get_str(digits.ptr, 10, &s.q);
    return digits;
}

fn report(init: std.process.Init, w: *std.Io.Writer, name: []const u8, n: u32, piDigits: *const fn (std.mem.Allocator, u32) anyerror![]u8) !void {
    const start = std.Io.Timestamp.now(init.io, .awake);
    const made = try piDigits(init.gpa, n);
    defer init.gpa.free(made);
    const elapsed = start.durationTo(std.Io.Timestamp.now(init.io, .awake));
    const digits = made[0..n];
    var sum: u32 = 0;
    for (digits) |digit| sum += digit - '0';
    try w.print("{s}, {d} digits: ends in {s}, sum of the digits = {d}\n", .{ name, n, digits[n - 10 ..], sum });
    const ms = @as(f64, @floatFromInt(elapsed.toNanoseconds())) / 1e6;
    std.debug.print("{s}, {d} digits: {d:.3} ms\n", .{ name, n, ms });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try report(init, w, "One digit at a time", 1000, oneDigitAtATime);
    try report(init, w, "Nine digits at a time", 1000, nineDigitsAtATime);
    try report(init, w, "All at once", 1000, allAtOnce);
    try report(init, w, "All at once", 10000, allAtOnce);
    try w.flush();
}
