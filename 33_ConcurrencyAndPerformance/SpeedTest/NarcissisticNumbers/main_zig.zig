// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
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

fn report(init: std.process.Init, w: *std.Io.Writer, name: []const u8, comptime search: anytype, comptime max_len: usize) !void {
    const start = std.Io.Timestamp.now(init.io, .awake);
    var found: List = try search(init.gpa, max_len);
    const elapsed = start.durationTo(std.Io.Timestamp.now(init.io, .awake));
    defer found.deinit(init.gpa);
    try w.print("{s}, up to {d} digits: {d} found\n", .{ name, max_len, found.items.len });
    for (found.items, 0..) |n, i| try w.print("{s}{d}", .{ if (i == 0) "" else " ", n });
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
    try w.flush();
}
