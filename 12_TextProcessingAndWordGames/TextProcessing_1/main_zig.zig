// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// x (>= 0) rounded to 3 decimals as thousandths, exactly from its binary value, ties to even (like C and Python;
// std's {d:.3} rounds the shortest decimal form instead).
fn milli(x: f64) u64 {
    const bits: u64 = @bitCast(x);
    const ex: i32 = @intCast((bits >> 52) & 0x7ff);
    var mant: u128 = bits & ((1 << 52) - 1);
    if (ex != 0) mant |= 1 << 52;
    const e: i32 = (if (ex == 0) 1 else ex) - 1075;
    const n: u128 = mant * 1000;
    if (e >= 0) return @intCast(n << @intCast(e));
    const s: u32 = @intCast(-e);
    if (s >= 120) return 0;
    var q: u128 = n >> @intCast(s);
    const r: u128 = n & ((@as(u128, 1) << @intCast(s)) - 1);
    const half: u128 = @as(u128, 1) << @intCast(s - 1);
    if (r > half or (r == half and (q & 1) == 1)) q += 1;
    return @intCast(q);
}

fn f3(buf: []u8, x: f64) []const u8 {
    const m = milli(x);
    return std.fmt.bufPrint(buf, "{d}.{d:0>3}", .{ m / 1000, m % 1000 }) catch unreachable;
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;
    var out_buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &out_buf);
    const w = &fw.interface;

    const data = try std.Io.Dir.cwd().readFileAlloc(io, "rsc/readings.txt", gpa, .limited(16 * 1024 * 1024));
    defer gpa.free(data);

    var grand_total: f64 = 0.0;
    var readings: u64 = 0;
    var date: []const u8 = "";
    var run: u32 = 0;
    var max_run: i64 = -1;
    var finish_line: []const u8 = "";

    var lines = std.mem.tokenizeAny(u8, data, "\n");
    while (lines.next()) |line| {
        var fields: [64][]const u8 = undefined;
        var nf: usize = 0;
        var it = std.mem.tokenizeAny(u8, line, " \t\r");
        while (it.next()) |f| {
            if (nf < fields.len) {
                fields[nf] = f;
                nf += 1;
            }
        }
        if (nf == 0) continue;
        date = fields[0];
        if (nf == 49) {
            var accept: u32 = 0;
            var total: f64 = 0.0;
            var i: usize = 1;
            while (i < nf) : (i += 2) {
                const flag = try std.fmt.parseInt(i32, fields[i + 1], 10);
                if (flag >= 1) {
                    accept += 1;
                    total += try std.fmt.parseFloat(f64, fields[i]);
                    if (@as(i64, run) > max_run) {
                        max_run = @as(i64, run);
                        finish_line = date;
                    }
                    run = 0;
                } else {
                    run += 1;
                }
            }
            grand_total += total;
            readings += accept;
            const avg: f64 = if (accept > 0) total / @as(f64, @floatFromInt(accept)) else 0.0;
            var b1: [32]u8 = undefined;
            var b2: [32]u8 = undefined;
            try w.print("Line:  {s}  Reject: {d:>2}  Accept: {d:>2}  Line_tot: {s:>7}  Line_avg: {s:>7}\n", .{ date, 24 - accept, accept, f3(&b1, total), f3(&b2, avg) });
        } else {
            try w.print("Line:  {s} does not have 49 fields and has been ignored\n", .{date});
        }
    }

    if (@as(i64, run) > max_run) {
        max_run = @as(i64, run);
        finish_line = date;
    }

    const average: f64 = if (readings > 0) grand_total / @as(f64, @floatFromInt(readings)) else 0.0;
    try w.print("\nFile     = readings.txt\n", .{});
    var b1: [32]u8 = undefined;
    var b2: [32]u8 = undefined;
    try w.print("Total    = {s:>7}\n", .{f3(&b1, grand_total)});
    try w.print("Readings = {d}\n", .{readings});
    try w.print("Average  = {s:<7}\n", .{f3(&b2, average)});
    try w.print("\nMaximum run of {d} consecutive false readings\n", .{max_run});
    try w.print("ends at line starting with date: {s}\n", .{finish_line});
    try w.flush();
}
