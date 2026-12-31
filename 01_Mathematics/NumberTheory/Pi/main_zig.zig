// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Gibbons' unbounded spigot with std.math.big.int.Managed; scratch values are reused, small constants are set into them.
const std = @import("std");
const Big = std.math.big.int.Managed;

fn cst(b: *Big, v: i64) !void {
    try b.set(v);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    var q = try Big.initSet(gpa, 1);
    defer q.deinit();
    var r = try Big.initSet(gpa, 0);
    defer r.deinit();
    var t = try Big.initSet(gpa, 1);
    defer t.deinit();
    var k = try Big.initSet(gpa, 1);
    defer k.deinit();
    var n = try Big.initSet(gpa, 3);
    defer n.deinit();
    var l = try Big.initSet(gpa, 3);
    defer l.deinit();
    var a = try Big.init(gpa);
    defer a.deinit();
    var b = try Big.init(gpa);
    defer b.deinit();
    var c = try Big.init(gpa);
    defer c.deinit();
    var nr = try Big.init(gpa);
    defer nr.deinit();
    var quo = try Big.init(gpa);
    defer quo.deinit();
    var rem = try Big.init(gpa);
    defer rem.deinit();
    var small = try Big.init(gpa);
    defer small.deinit();

    var count: usize = 0;
    while (count < 1000) {
        // 4q + r - t < n t
        try cst(&small, 4);
        try a.mul(&q, &small);
        try a.add(&a, &r);
        try a.sub(&a, &t);
        try b.mul(&n, &t);
        if (a.order(b) == .lt) {
            try w.print("{d}", .{try n.toInt(u8)});
            count += 1;
            if (count % 40 == 0) try w.writeAll("\n");
            // nr = 10 (r - n t)
            try nr.sub(&r, &b);
            try cst(&small, 10);
            try nr.mul(&nr, &small);
            // n = 10 (3q + r) // t - 10 n
            try cst(&small, 3);
            try a.mul(&q, &small);
            try a.add(&a, &r);
            try cst(&small, 10);
            try a.mul(&a, &small);
            try quo.divFloor(&rem, &a, &t);
            try n.mul(&n, &small);
            try n.sub(&quo, &n);
            try q.mul(&q, &small);
            try r.copy(nr.toConst());
        } else {
            // nr = (2q + r) l
            try cst(&small, 2);
            try nr.mul(&q, &small);
            try nr.add(&nr, &r);
            try nr.mul(&nr, &l);
            // nn = (q (7k) + 2 + r l) // (t l)
            try cst(&small, 7);
            try a.mul(&k, &small);
            try a.mul(&a, &q);
            try cst(&small, 2);
            try a.add(&a, &small);
            try b.mul(&r, &l);
            try a.add(&a, &b);
            try c.mul(&t, &l);
            try quo.divFloor(&rem, &a, &c);
            try q.mul(&q, &k);
            try t.copy(c.toConst());
            try cst(&small, 2);
            try l.add(&l, &small);
            try cst(&small, 1);
            try k.add(&k, &small);
            try n.copy(quo.toConst());
            try r.copy(nr.toConst());
        }
    }
    try w.flush();
}
