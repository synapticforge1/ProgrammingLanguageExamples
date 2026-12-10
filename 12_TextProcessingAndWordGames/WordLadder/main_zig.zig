// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cpp.cpp (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Returns true if slices a and b differ in exactly one position.
fn oneAway(a: []const u8, b: []const u8) bool {
    if (a.len != b.len) return false;
    var diff: usize = 0;
    for (a, b) |x, y| {
        if (x != y) {
            diff += 1;
            if (diff > 1) return false;
        }
    }
    return diff == 1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
fn wordLadder(gpa: std.mem.Allocator, w: *std.Io.Writer, words: []const []const u8, from: []const u8, to: []const u8) !void {
    var s: ?usize = null;
    var t: ?usize = null;
    for (words, 0..) |x, i| {
        if (s == null and std.mem.eql(u8, x, from)) s = i;
        if (t == null and std.mem.eql(u8, x, to)) t = i;
    }
    if (s == null) return w.print("Word '{s}' not in dictionary.\n", .{from});
    if (t == null) return w.print("Word '{s}' not in dictionary.\n", .{to});
    const parent = try gpa.alloc(isize, words.len);
    defer gpa.free(parent);
    @memset(parent, -2);
    var queue: std.ArrayList(usize) = .empty;
    defer queue.deinit(gpa);
    parent[s.?] = -1;
    try queue.append(gpa, s.?);
    var head: usize = 0;
    while (head < queue.items.len) {
        const cur = queue.items[head];
        head += 1;
        for (words, 0..) |x, i| {
            if (parent[i] != -2 or !oneAway(x, words[cur])) continue;
            parent[i] = @intCast(cur);
            if (i == t.?) {
                var path: std.ArrayList(usize) = .empty;
                defer path.deinit(gpa);
                var k: isize = @intCast(i);
                while (k != -1) : (k = parent[@intCast(k)]) try path.append(gpa, @intCast(k));
                var n = path.items.len;
                while (n > 0) {
                    n -= 1;
                    try w.print("{s}{s}", .{ words[path.items[n]], if (n > 0) " -> " else "\n" });
                }
                return;
            }
            try queue.append(gpa, i);
        }
    }
    try w.print("{s} can not be turned into {s}\n", .{ from, to });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const data = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/unixdict.txt", gpa, .limited(1 << 24));
    defer gpa.free(data);
    var words: std.ArrayList([]const u8) = .empty;
    defer words.deinit(gpa);
    var it = std.mem.tokenizeAny(u8, data, "\r\n \t");
    while (it.next()) |tok| try words.append(gpa, tok);

    const pairs = [_][2][]const u8{
        .{ "boy", "man" }, .{ "girl", "lady" }, .{ "john", "jane" }, .{ "alien", "drool" }, .{ "child", "adult" },
    };
    for (pairs) |p| try wordLadder(gpa, w, words.items, p[0], p[1]);
    try w.flush();
}
