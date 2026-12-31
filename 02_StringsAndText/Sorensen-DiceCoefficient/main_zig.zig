// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Tokens are slices of the lowercased text (bigrams are two UTF-8 code points); a multiset is a sorted token list.
const std = @import("std");

const Scored = struct { val: f64, task: []const u8 };

fn lessBytes(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.order(u8, a, b) == .lt;
}

// convert a phrase into a sorted list of bigram tokens of its words
fn tokenizetext(gpa: std.mem.Allocator, lower: []const u8) ![][]const u8 {
    var arr: std.ArrayList([]const u8) = .empty;
    var words = std.mem.splitScalar(u8, lower, ' ');
    while (words.next()) |word| {
        if (word.len == 0) continue;
        var it = (try std.unicode.Utf8View.init(word)).iterator();
        _ = it.nextCodepointSlice();
        var prev_start: usize = 0;
        var count: usize = 1;
        while (it.nextCodepointSlice()) |cp| {
            try arr.append(gpa, word[prev_start..it.i]);
            prev_start = it.i - cp.len;
            count += 1;
        }
        if (count == 1) try arr.append(gpa, word);
    }
    std.mem.sort([]const u8, arr.items, {}, lessBytes);
    return arr.toOwnedSlice(gpa);
}

// Sorenson-Dice similarity of multisets
fn sorensonDice(gpa: std.mem.Allocator, text1: []const u8, text2: []const u8) !f64 {
    const l1 = try std.ascii.allocLowerString(gpa, text1);
    defer gpa.free(l1);
    const l2 = try std.ascii.allocLowerString(gpa, text2);
    defer gpa.free(l2);
    const bc1 = try tokenizetext(gpa, l1);
    defer gpa.free(bc1);
    const bc2 = try tokenizetext(gpa, l2);
    defer gpa.free(bc2);
    var inter: usize = 0;
    var i: usize = 0;
    var j: usize = 0;
    while (i < bc1.len and j < bc2.len) {
        switch (std.mem.order(u8, bc1[i], bc2[j])) {
            .lt => i += 1,
            .gt => j += 1,
            .eq => {
                inter += 1;
                i += 1;
                j += 1;
            },
        }
    }
    return 2.0 * @as(f64, @floatFromInt(inter)) / @as(f64, @floatFromInt(bc1.len + bc2.len));
}

// value descending, ties by task text descending
fn better(_: void, a: Scored, b: Scored) bool {
    if (a.val != b.val) return a.val > b.val;
    return std.mem.order(u8, a.task, b.task) == .gt;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/tasklist_sorenson.txt", gpa, .unlimited);
    defer gpa.free(text);

    var tasks: std.ArrayList([]const u8) = .empty;
    defer tasks.deinit(gpa);
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| try tasks.append(gpa, line);

    const scored = try gpa.alloc(Scored, tasks.items.len);
    defer gpa.free(scored);
    const tests = [_][]const u8{ "Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers" };
    for (tests) |testtext| {
        for (tasks.items, 0..) |t, k| scored[k] = .{ .val = try sorensonDice(gpa, testtext, t), .task = t };
        std.mem.sort(Scored, scored, {}, better);
        try w.print("\n{s}:\n", .{testtext});
        for (scored[0..5]) |s| try w.print("  {d:.6}  {s}\n", .{ s.val, s.task });
    }
    try w.flush();
}
