// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
const std = @import("std");

const MAXN = 7;
const MAXP = 5040; // MAXN!
const MAXSP = 40000; // longer than MAXN * MAXN!

const Perm = [MAXN]u8; // only the first n bytes are used

const State = struct {
    n: usize = 0,
    allperms: [MAXP]Perm = undefined,
    nperms: usize = 0,
    sp: [MAXSP]u8 = undefined,
    splen: usize = 0,

    fn spStr(self: *const State) []const u8 {
        return self.sp[0..self.splen];
    }

    fn append(self: *State, s: []const u8) void {
        @memcpy(self.sp[self.splen..][0..s.len], s);
        self.splen += s.len;
    }

    fn contains(self: *const State, p: []const u8) bool {
        return std.mem.indexOf(u8, self.spStr(), p) != null;
    }

    fn perm(self: *const State, i: usize) []const u8 {
        return self.allperms[i][0..self.n];
    }
};

// All arrangements of the bytes of s by position, in lexicographic index order (like itertools.permutations).
fn permute(s: []const u8, depth: usize, used: *[MAXN]bool, cur: *Perm, out: []Perm, cnt: *usize) void {
    if (depth == s.len) {
        out[cnt.*] = cur.*;
        cnt.* += 1;
        return;
    }
    for (0..s.len) |i| {
        if (used[i]) continue;
        used[i] = true;
        cur[depth] = s[i];
        permute(s, depth + 1, used, cur, out, cnt);
        used[i] = false;
    }
}

fn genPerms(s: []const u8, out: []Perm) usize {
    var used: [MAXN]bool = @splat(false);
    var cur: Perm = undefined;
    var cnt: usize = 0;
    permute(s, 0, &used, &cur, out, &cnt);
    return cnt;
}

fn setup(st: *State, n: usize) void {
    st.n = n;
    st.nperms = genPerms("ABCDEFGHIJKLMNOPQRSTUVWXYZ"[0..n], &st.allperms);
    st.splen = 0;
}

fn check(st: *const State) void {
    for (0..st.nperms) |i| {
        if (!st.contains(st.perm(i))) @panic("Not every permutation is in the superpermutation");
    }
}

fn findPerm(st: *const State, p: []const u8) ?usize {
    var lo: usize = 0;
    var hi: usize = st.nperms;
    while (lo < hi) {
        const mid = (lo + hi) / 2;
        switch (std.mem.order(u8, p, st.perm(mid))) {
            .eq => return mid,
            .lt => hi = mid,
            .gt => lo = mid + 1,
        }
    }
    return null;
}

var trials: [720]Perm = undefined;
var tofind: [MAXP]bool = undefined;
var taken: [MAXP]bool = undefined;

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
fn sPerm0(st: *State, n: usize) void {
    setup(st, n);
    @memset(tofind[0..st.nperms], true);
    tofind[0] = false;
    var left = st.nperms - 1;
    st.append(st.perm(0));
    while (left > 0) {
        var done = false;
        var skip: usize = 1;
        while (skip < n and !done) : (skip += 1) {
            const nt = genPerms(st.spStr()[st.splen - n ..][0..skip], &trials);
            for (0..nt) |t| {
                var buf: [MAXN]u8 = undefined;
                @memcpy(buf[0 .. n - skip], st.spStr()[st.splen - (n - skip) ..]);
                @memcpy(buf[n - skip .. n], trials[t][0..skip]);
                if (findPerm(st, buf[0..n])) |idx| {
                    if (tofind[idx]) {
                        st.append(trials[t][0..skip]);
                        tofind[idx] = false;
                        left -= 1;
                        done = true;
                        break;
                    }
                }
            }
        }
        if (!done) @panic("no progress");
    }
    check(st);
}

// Concatenate all perms, last to first, if not already part of the concatenation.
fn sPerm1(st: *State, n: usize) void {
    setup(st, n);
    var i = st.nperms;
    while (i > 0) {
        i -= 1;
        if (!st.contains(st.perm(i))) st.append(st.perm(i));
    }
    check(st);
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
fn sPerm2(st: *State, n: usize) void {
    setup(st, n);
    var lo: usize = 0;
    var hi: usize = st.nperms; // perms[lo, hi) remain
    while (lo < hi) {
        const a = st.perm(lo);
        lo += 1;
        if (!st.contains(a)) st.append(a);
        if (lo < hi) {
            hi -= 1;
            const b = st.perm(hi);
            if (!st.contains(b)) st.append(b);
        }
    }
    check(st);
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
fn sPerm3(st: *State, n: usize, sign: i32) void {
    setup(st, n);
    @memset(taken[0..st.nperms], false);
    var left = st.nperms;
    while (left > 0) : (left -= 1) {
        const lastn = if (st.splen < n) st.spStr() else st.spStr()[st.splen - n ..];
        var best: usize = 0;
        var best_val: i32 = std.math.minInt(i32);
        for (0..st.nperms) |i| {
            if (taken[i]) continue;
            var score: i32 = 0;
            for (0..@min(n, lastn.len)) |j| {
                if (st.allperms[i][j] == lastn[j]) score += 1;
            }
            if (sign * score > best_val) {
                best_val = sign * score;
                best = i;
            }
        }
        taken[best] = true;
        if (!st.contains(st.perm(best))) st.append(st.perm(best));
    }
    check(st);
}

fn sPerm3Max(st: *State, n: usize) void {
    sPerm3(st, n, 1);
}
fn sPerm3Min(st: *State, n: usize) void {
    sPerm3(st, n, -1);
}

const Algo = struct {
    name: []const u8,
    doc: []const u8,
    func: *const fn (*State, usize) void,
};

const algos = [_]Algo{
    .{ .name = "s_perm0", .doc = "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", .func = sPerm0 },
    .{ .name = "s_perm1", .doc = "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", .func = sPerm1 },
    .{ .name = "s_perm2", .doc = "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", .func = sPerm2 },
    .{ .name = "s_perm3_max", .doc = "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", .func = sPerm3Max },
    .{ .name = "s_perm3_min", .doc = "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", .func = sPerm3Min },
};

var state: State = .{};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var longest: [MAXN + 1]u64 = undefined;
    var f: u64 = 1;
    for (0..MAXN + 1) |n| {
        if (n > 0) f *= n;
        longest[n] = f * n;
    }

    try w.print("Generate a short Superpermutation of n characters A... as a string using various algorithms.\n", .{});
    var weights: [algos.len]f64 = undefined;
    var runtimes: [algos.len]f64 = undefined;
    for (algos, 0..) |a, ai| {
        try w.print("\n###\n### {s}\n###\n", .{a.name});
        try w.print("\n{s}\n\n", .{a.doc});
        var weight: f64 = 1.0;
        var runtime: f64 = 0.0;
        for (1..MAXN + 1) |n| {
            const start = std.Io.Clock.awake.now(init.io).nanoseconds;
            a.func(&state, n);
            runtime += @as(f64, @floatFromInt(std.Io.Clock.awake.now(init.io).nanoseconds - start)) / 1e9;
            const len = state.splen;
            const r = @as(f64, @floatFromInt(len)) / @as(f64, @floatFromInt(longest[n]));
            const wt = r * r;
            try w.print("  For N={d}: SP length {d:>5} Max: {d:>5} Weight: {d:>5.2}\n", .{ n, len, longest[n], wt });
            weight *= wt;
        }
        weight = 1.0 / std.math.pow(f64, weight, 1.0 / @as(f64, MAXN));
        try w.print("{s: >29} Overall Weight: {d:>5.2}\n", .{ "", weight });
        weights[ai] = weight;
        try w.flush();
        std.debug.print("  {s}: {d:.1} seconds\n", .{ a.name, runtime });
        runtimes[ai] = runtime;
    }

    try w.print("\n###\n### Algorithms ordered by shortest superpermutations first\n###\n", .{});
    var order = [_]usize{ 0, 1, 2, 3, 4 };
    var i: usize = 1;
    while (i < order.len) : (i += 1) {
        var j = i;
        while (j > 0 and weights[order[j]] > weights[order[j - 1]]) : (j -= 1) {
            std.mem.swap(usize, &order[j], &order[j - 1]);
        }
    }
    for (order) |k| try w.print("{s: >12} ({d:.3})\n", .{ algos[k].name, weights[k] });
    try w.flush();

    std.debug.print("\n###\n### Algorithms ordered by shortest runtime first\n###\n", .{});
    order = .{ 0, 1, 2, 3, 4 };
    i = 1;
    while (i < order.len) : (i += 1) {
        var j = i;
        while (j > 0 and runtimes[order[j]] < runtimes[order[j - 1]]) : (j -= 1) {
            std.mem.swap(usize, &order[j], &order[j - 1]);
        }
    }
    for (order) |k| std.debug.print("{s: >12} ({d:.3})\n", .{ algos[k].name, runtimes[k] });
}
