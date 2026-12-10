// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const names = [5][]const u8{ "Baker", "Cooper", "Fletcher", "Miller", "Smith" };

fn absDiff(a: i32, b: i32) i32 {
    return if (a > b) a - b else b - a;
}

fn ok(p: [5]i32) bool {
    const b = p[0];
    const c = p[1];
    const f = p[2];
    const m = p[3];
    const s = p[4];
    return b != 5 and c != 1 and f != 1 and f != 5 and c < m and absDiff(s, f) > 1 and absDiff(c, f) > 1;
}

// Fills p[k..] with the unused floors; returns true at the first arrangement that satisfies ok().
fn search(p: *[5]i32, used: *[6]bool, k: usize) bool {
    if (k == 5) return ok(p.*);
    var floor: i32 = 1;
    while (floor <= 5) : (floor += 1) {
        const u: usize = @intCast(floor);
        if (used[u]) continue;
        used[u] = true;
        p[k] = floor;
        if (search(p, used, k + 1)) return true;
        used[u] = false;
    }
    return false;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var p = [5]i32{ 0, 0, 0, 0, 0 };
    var used = [6]bool{ false, false, false, false, false, false };
    if (search(&p, &used, 0)) {
        for (names, 0..) |name, i| try w.print("{s} {d}\n", .{ name, p[i] });
    } else {
        try w.print("No solution found.\n", .{});
    }
    try w.flush();
}
