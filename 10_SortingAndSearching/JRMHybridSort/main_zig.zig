// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or std.sort.pdq (pattern-defeating quicksort) otherwise.
const std = @import("std");

fn lessThan(_: void, a: i32, b: i32) bool {
    return a < b;
}

fn builtinSort(a: []i32) void {
    std.sort.pdq(i32, a, {}, lessThan);
}

fn radixSort(a: []i32, mx: i32, tmp: []i32) void {
    const n = a.len;
    var src = a;
    var dst = tmp[0..n];
    var shift: u5 = 0;
    while ((mx >> shift) > 0) {
        var cnt: [257]usize = @splat(0);
        for (src) |v| cnt[@as(usize, @intCast((v >> shift) & 255)) + 1] += 1;
        for (0..256) |i| cnt[i + 1] += cnt[i];
        for (src) |v| {
            const k: usize = @intCast((v >> shift) & 255);
            dst[cnt[k]] = v;
            cnt[k] += 1;
        }
        const t = src;
        src = dst;
        dst = t;
        if (shift == 24) break;
        shift += 8;
    }
    if (src.ptr != a.ptr) @memcpy(a, src);
}

fn engineSort(a: []i32, tmp: []i32) void {
    const n = a.len;
    var is_sorted = true;
    var is_rev = true;
    var mn = a[0];
    var mx = a[0];
    for (1..n) |i| {
        if (a[i] < a[i - 1]) is_sorted = false;
        if (a[i] > a[i - 1]) is_rev = false;
        if (a[i] < mn) mn = a[i];
        if (a[i] > mx) mx = a[i];
    }
    if (is_sorted) return;
    if (is_rev) {
        std.mem.reverse(i32, a);
        return;
    }
    if (@as(i64, mx) - mn < @as(i64, @intCast(n)) * 5 and mn >= 0) {
        radixSort(a, mx, tmp);
    } else {
        builtinSort(a);
    }
}

fn hybridSort(a: []i32, tmp: []i32) void {
    const n = a.len;
    if (n < 10000) {
        builtinSort(a);
        return;
    }
    const f = a[0];
    const m = a[n / 2];
    const l = a[n - 1];
    const structured = (f <= m and m <= l) or (f >= m and m >= l);
    if (structured) builtinSort(a) else engineSort(a, tmp);
}

// Park-Miller "minstd": state starts at 1 for each size.
var seed: u64 = 0;
fn minstd() u32 {
    seed = seed * 48271 % 2147483647;
    return @intCast(seed);
}

fn makeData(scene: usize, d: []i32) void {
    const size = d.len;
    seed = 1;
    for (d, 0..) |*p, i| {
        p.* = switch (scene) {
            0 => 1,
            1 => @intCast(i),
            2 => @intCast(minstd() % @as(u32, @intCast(size + 1))),
            else => @intCast(size - i),
        };
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var ebuf: [4096]u8 = undefined;
    var ew: std.Io.File.Writer = .init(.stderr(), init.io, &ebuf);
    const e = &ew.interface;
    const gpa = init.gpa;
    const sizes = [_]usize{ 1000, 10000, 100000, 1000000 };
    const scenes = [_][]const u8{ "ones", "ascending", "random", "descending" };
    const names = [_][]const u8{ "pdq_builtin", "RADIX_ENGINE", "ZIG_HYBRID" };
    const data = try gpa.alloc(i32, 1000000);
    defer gpa.free(data);
    const tmp = try gpa.alloc(i32, 1000000);
    defer gpa.free(tmp);
    var first: [4][]i32 = undefined; // the first algorithm's result for each size
    for (sizes, 0..) |n, si| first[si] = try gpa.alloc(i32, n);
    defer for (first) |f| gpa.free(f);

    try e.print("{s:<20}", .{"Algorithm"});
    for (sizes) |s| try e.print(" {d:<10}", .{s});
    try e.print("\n", .{});
    for (scenes, 0..) |scene, sc| {
        try e.print("\n--- Data: {s} ---\n", .{scene});
        var agree = [_]bool{ true, true, true, true }; // every result so far sorted and equal to the first
        for (names, 0..) |name, al| {
            try e.print("{s:<20}", .{name});
            for (sizes, 0..) |n, si| {
                const d = data[0..n];
                makeData(sc, d);
                var sum: i64 = 0;
                for (d) |v| sum += v;
                const t0 = std.Io.Timestamp.now(init.io, .awake);
                switch (al) {
                    0 => builtinSort(d),
                    1 => engineSort(d, tmp),
                    else => hybridSort(d, tmp),
                }
                const t1 = std.Io.Timestamp.now(init.io, .awake);
                var sum2: i64 = 0;
                for (d, 0..) |v, i| {
                    sum2 += v;
                    if (i > 0 and v < d[i - 1]) agree[si] = false;
                }
                if (sum != sum2) agree[si] = false;
                if (al == 0) @memcpy(first[si], d) else if (!std.mem.eql(i32, first[si], d)) agree[si] = false;
                const secs: f64 = @as(f64, @floatFromInt(t0.durationTo(t1).nanoseconds)) / 1e9;
                var tb: [32]u8 = undefined;
                const ts = try std.fmt.bufPrint(&tb, "{d:.4}", .{secs});
                try e.print("{s:<11}", .{ts});
            }
            try e.print("\n", .{});
        }
        try e.flush();
        for (sizes, 0..) |n, si| {
            if (!agree[si]) {
                try w.print("MISMATCH in {s} {d}\n", .{ scene, n });
                try w.flush();
                std.process.exit(1);
            }
            var sum: i64 = 0;
            for (first[si]) |v| sum += v;
            try w.print("{s:<10} {d:>7}: sorted, sum {d}, min {d}, max {d}\n", .{ scene, n, sum, first[si][0], first[si][n - 1] });
        }
    }
    try w.print("All sorts agree.\n", .{});
    try w.flush();
}
