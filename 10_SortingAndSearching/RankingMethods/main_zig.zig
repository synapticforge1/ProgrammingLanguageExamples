// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution in this format). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Entry = struct { score: i32, name: []const u8 };

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const scores = [_]Entry{
        .{ .score = 44, .name = "Solomon" }, .{ .score = 42, .name = "Jason" }, .{ .score = 42, .name = "Errol" },
        .{ .score = 41, .name = "Garry" }, .{ .score = 41, .name = "Bernard" }, .{ .score = 41, .name = "Barry" },
        .{ .score = 39, .name = "Stephen" },
    };
    const n = scores.len;
    const names = [_][]const u8{ "scRank", "mcRank", "dRank", "oRank", "fRank" };
    try w.print("\nScores to be ranked (best first):\n", .{});
    for (scores) |e| try w.print("        {d} {s}\n", .{ e.score, e.name });
    for (names, 0..) |name, m| {
        try w.print("\n{s}:\n", .{name});
        var dense: usize = 0;
        for (0..n) |i| {
            var lo = i;
            var hi = i;
            while (lo > 0 and scores[lo - 1].score == scores[i].score) lo -= 1;
            while (hi < n - 1 and scores[hi + 1].score == scores[i].score) hi += 1; // tied run [lo, hi]
            if (i == lo) dense += 1;
            if (m == 4) {
                const twice = lo + hi + 2; // mean rank is twice / 2
                try w.print("  {d}.{s}, [{d}, '{s}']\n", .{ twice / 2, if (twice % 2 == 1) "5" else "0", scores[i].score, scores[i].name });
            } else {
                const rank = switch (m) {
                    0 => lo + 1,
                    1 => hi + 1,
                    2 => dense,
                    else => i + 1,
                };
                try w.print("  {d: >3}, [{d}, '{s}']\n", .{ rank, scores[i].score, scores[i].name });
            }
        }
    }
    try w.flush();
}
