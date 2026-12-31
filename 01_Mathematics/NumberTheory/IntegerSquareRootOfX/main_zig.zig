// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Transliterated from main_py.py (Rosetta Code has no Zig solution); the big integer is std.math.big.int.Managed. Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const Managed = std.math.big.int.Managed;

fn isqrt(gpa: std.mem.Allocator, x: *const Managed) !Managed {
    var q = try Managed.initSet(gpa, 1);
    defer q.deinit();
    while (q.toConst().order(x.toConst()) != .gt) {
        try q.shiftLeft(&q, 2);
    }
    var z = try x.clone();
    defer z.deinit();
    var r = try Managed.initSet(gpa, 0);
    errdefer r.deinit();
    var t = try Managed.init(gpa);
    defer t.deinit();
    while (q.toConst().orderAgainstScalar(1) == .gt) {
        try q.shiftRight(&q, 2);
        try t.sub(&z, &r);
        try t.sub(&t, &q);
        try r.shiftRight(&r, 1);
        if (t.toConst().orderAgainstScalar(0) != .lt) {
            try z.copy(t.toConst());
            try r.add(&r, &q);
        }
    }
    return r;
}

fn commatize(gpa: std.mem.Allocator, v: *const Managed) ![]u8 {
    const s = try v.toString(gpa, 10, .lower);
    defer gpa.free(s);
    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(gpa);
    for (s, 0..) |c, i| {
        if (i > 0 and (s.len - i) % 3 == 0) try out.append(gpa, ',');
        try out.append(gpa, c);
    }
    return out.toOwnedSlice(gpa);
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.print("The integer square root of integers from 0 to 65 are:\n", .{});
    var i: usize = 0;
    while (i <= 65) : (i += 1) {
        var x = try Managed.initSet(gpa, i);
        defer x.deinit();
        var r = try isqrt(gpa, &x);
        defer r.deinit();
        try w.print("{d} ", .{r.toInt(u64) catch 0});
    }
    try w.print("\n", .{});

    try w.print("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:\n", .{});
    try w.print("power                                    7 ^ power                                                 integer square root\n", .{});
    try w.print("----- --------------------------------------------------------------------------------- -----------------------------------------\n", .{});
    var pow7 = try Managed.initSet(gpa, 7);
    defer pow7.deinit();
    var bi49 = try Managed.initSet(gpa, 49);
    defer bi49.deinit();
    var k: usize = 1;
    while (k <= 73) : (k += 2) {
        var r = try isqrt(gpa, &pow7);
        defer r.deinit();
        const a = try commatize(gpa, &pow7);
        defer gpa.free(a);
        const b = try commatize(gpa, &r);
        defer gpa.free(b);
        try w.print("{d:>2} {s:>84}   {s:>41}\n", .{ k, a, b });
        try pow7.mul(&pow7, &bi49);
    }
    try w.flush();
}
