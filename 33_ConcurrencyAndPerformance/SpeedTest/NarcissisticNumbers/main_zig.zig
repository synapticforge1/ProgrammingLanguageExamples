// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
const std = @import("std");

const Allocator = std.mem.Allocator;
const List = std.ArrayList(u64);

fn powers(exponent: u64) [10]u64 {
    var power: [10]u64 = undefined;
    for (&power, 0..) |*p, d| p.* = std.math.pow(u64, d, exponent);
    return power;
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
fn byDivision(gpa: Allocator, max_len: usize) !List {
    var found: List = .empty;
    for (1..max_len + 1) |length| {
        const power = powers(length);
        const end = std.math.pow(u64, 10, length);
        for (if (length == 1) 0 else end / 10..end) |n| {
            var rest: u64 = n;
            var total: u64 = 0;
            while (rest > 0) : (rest /= 10) total += power[rest % 10];
            if (total == n) try found.append(gpa, n);
        }
    }
    return found;
}

// Tests every number; reads the digits from its text and computes each power again.
fn byText(gpa: Allocator, max_len: usize) !List {
    var found: List = .empty;
    for (0..std.math.pow(u64, 10, max_len)) |n| {
        var buf: [20]u8 = undefined;
        const text = try std.fmt.bufPrint(&buf, "{d}", .{n});
        var total: u64 = 0;
        for (text) |c| total += std.math.pow(u64, c - '0', text.len);
        if (total == n) try found.append(gpa, n);
    }
    return found;
}

// The third method does not count digits in an array, as the Python version does, but in one 64-bit tally: four bits for
// each digit from 1 to 9 (enough for 15 places). Two combinations are then compared with one ==, and a table with the
// tallies of 0 to 999 handles three digits of a sum at a time. Zeros are not counted: the length of the sum settles them.
fn tallyDigit(digit: usize) u64 {
    return if (digit == 0) 0 else @as(u64, 1) << @intCast(4 * digit);
}

// Made by the compiler.
const tally_of: [1000]u64 = blk: {
    @setEvalBranchQuota(10_000);
    var table: [1000]u64 = undefined;
    for (&table, 0..) |*t, n| t.* = tallyDigit(n / 100) + tallyDigit(n / 10 % 10) + tallyDigit(n % 10);
    break :blk table;
};

const Search = struct {
    gpa: Allocator,
    power: [10]u64,
    low: u64, // the numbers with the right length: low <= n < high
    high: u64,
    found: *List,

    // A sum is narcissistic when its own digits are the combination that made it.
    fn check(s: *const Search, total: u64, tally: u64) !void {
        if (total < s.low or total >= s.high) return;
        var rest = total;
        var own: u64 = 0;
        while (rest > 0) : (rest /= 1000) own += tally_of[rest % 1000];
        if (own == tally) try s.found.append(s.gpa, total);
    }

    // Adds `places` more digits, none larger than `digit`. Because `places` is known at compile time, the compiler turns the
    // recursion into nested loops, one for each place.
    fn extend(s: *const Search, comptime places: usize, digit: usize, total: u64, tally: u64) Allocator.Error!void {
        var d = digit + 1;
        while (d > 0) {
            d -= 1;
            const next_total = total + s.power[d];
            const next_tally = tally + tallyDigit(d);
            if (places == 1) {
                try s.check(next_total, next_tally);
            } else {
                try s.extend(places - 1, d, next_total, next_tally);
            }
        }
    }
};

// Tries each combination of digits once.
fn byCombinations(gpa: Allocator, comptime max_len: usize) !List {
    var found: List = .empty;
    inline for (1..max_len + 1) |length| {
        const high = std.math.pow(u64, 10, length);
        const search: Search = .{
            .gpa = gpa,
            .power = powers(length),
            .low = if (length == 1) 0 else high / 10,
            .high = high,
            .found = &found,
        };
        try search.extend(length, 9, 0, 0);
    }
    std.mem.sort(u64, found.items, {}, std.sort.asc(u64));
    return found;
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
const parts = 4;
const part_digits = 15;
const max_digits = parts * part_digits;
const part_limit = std.math.pow(u64, 10, part_digits);

// What one of each digit in a part is worth: 10^14 to 1. Made by the compiler.
const unit: [part_digits]u64 = blk: {
    var table: [part_digits]u64 = undefined;
    for (&table, 0..) |*u, i| u.* = std.math.pow(u64, 10, part_digits - 1 - i);
    break :blk table;
};

const Sum = struct {
    part: [parts]u64 = @splat(0),

    // This sum + times * power.
    fn plus(sum: Sum, power: Sum, times: u64) Sum {
        var result: Sum = .{};
        var carry: u64 = 0;
        var i: usize = parts;
        while (i > 0) {
            i -= 1;
            const value = sum.part[i] + power.part[i] * times + carry;
            carry = value / part_limit;
            result.part[i] = value % part_limit;
        }
        return result;
    }

    fn digitAt(sum: *const Sum, place: usize) u8 {
        return @intCast(sum.part[place / part_digits] / unit[place % part_digits] % 10);
    }
};

const Fitting = struct {
    gpa: Allocator,
    power: [10]Sum = @splat(.{ .part = .{ 0, 0, 0, 1 } }),
    count: [10]u8 = @splat(0),
    length: usize = 0,
    found: std.ArrayList([max_digits]u8) = .empty, // as text, with zeros in front

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    fn fill(f: *Fitting, digit: usize, places: usize, total: Sum, fixed: usize, seen: [10]u8, small: usize) Allocator.Error!void {
        const top = total.plus(f.power[digit], places);
        const first = max_digits - f.length; // the place of the first digit; those before it must stay 0
        var now_seen = seen;
        var now_small = small;
        var place = fixed;
        while (place < max_digits) : (place += 1) {
            const d = total.digitAt(place);
            if (d != top.digitAt(place)) break;
            if (place < first) {
                if (d != 0) return;
                continue;
            }
            if (d == 0 and place == first and f.length > 1) return;
            now_seen[d] += 1;
            if (d > digit) {
                if (now_seen[d] > f.count[d]) return;
            } else {
                now_small += 1;
                if (now_small > places) return;
            }
        }
        if (place == max_digits) { // the limits are equal, and every digit fits
            var text: [max_digits]u8 = undefined;
            for (&text, 0..) |*c, i| c.* = '0' + total.digitAt(i);
            return f.found.append(f.gpa, text);
        }
        const least: usize = now_seen[digit];
        now_small -= least;
        for (least..places - now_small + 1) |times| {
            f.count[digit] = @intCast(times);
            try f.fill(digit - 1, places - times, total.plus(f.power[digit], times), place, now_seen, now_small);
        }
    }

    fn lessThan(_: void, a: [max_digits]u8, b: [max_digits]u8) bool {
        return std.mem.lessThan(u8, &a, &b);
    }
};

fn byFitting(gpa: Allocator, max_len: usize) !std.ArrayList([max_digits]u8) {
    var f: Fitting = .{ .gpa = gpa };
    for (1..max_len + 1) |length| {
        f.length = length;
        for (&f.power, 0..) |*p, d| p.* = (Sum{}).plus(p.*, d);
        try f.fill(9, length, .{}, 0, @splat(0), 0);
    }
    std.mem.sort([max_digits]u8, f.found.items, {}, Fitting.lessThan);
    return f.found;
}

fn report(init: std.process.Init, w: *std.Io.Writer, name: []const u8, comptime search: anytype, comptime max_len: usize) !void {
    const start = std.Io.Timestamp.now(init.io, .awake);
    var found = try search(init.gpa, max_len);
    const elapsed = start.durationTo(std.Io.Timestamp.now(init.io, .awake));
    defer found.deinit(init.gpa);
    try w.print("{s}, up to {d} digits: {d} found\n", .{ name, max_len, found.items.len });
    for (found.items, 0..) |n, i| {
        if (i > 0) try w.print(" ", .{});
        if (@TypeOf(n) == u64) {
            try w.print("{d}", .{n});
        } else {
            const start_at = std.mem.indexOfNone(u8, &n, "0") orelse n.len - 1;
            try w.print("{s}", .{n[start_at..]});
        }
    }
    try w.print("\n", .{});
    const ms = @as(f64, @floatFromInt(elapsed.toNanoseconds())) / 1e6;
    std.debug.print("{s}, up to {d} digits: {d:.3} ms\n", .{ name, max_len, ms });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try report(init, w, "Every number, by division", byDivision, 6);
    try report(init, w, "Every number, by text", byText, 6);
    try report(init, w, "Each combination of digits", byCombinations, 6);
    try report(init, w, "Each combination of digits", byCombinations, 15);
    try report(init, w, "Combinations that still fit", byFitting, 15);
    try report(init, w, "Combinations that still fit", byFitting, 60);
    try w.flush();
}
