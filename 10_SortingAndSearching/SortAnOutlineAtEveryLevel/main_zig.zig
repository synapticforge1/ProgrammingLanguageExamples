// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (shared test data and output). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Node = struct { text: []const u8, level: usize, parent: i32 };

const Outline = struct {
    nodes: std.ArrayList(Node) = .empty,
    indent: []const u8 = "    ",
};

// like the Python split_line: all-blank lines give (line, " ")
fn splitLine(line: []const u8) struct { []const u8, []const u8 } {
    for (line, 0..) |c, i| {
        if (c != ' ' and c != '\t') return .{ line[0..i], line[i..] };
    }
    return .{ line, " " };
}

// returns the failing line index (or a negative value for mixed indentation) via error
const ParseError = error{ MixedIndent, InvalidIndent, OutOfMemory };

fn parse(gpa: std.mem.Allocator, text: []const u8, bad_line: *usize) ParseError!Outline {
    var o: Outline = .{};
    var lines: std.ArrayList([]const u8) = .empty;
    defer lines.deinit(gpa);
    var it = std.mem.splitScalar(u8, text, '\n');
    while (it.next()) |l| try lines.append(gpa, l);
    for (lines.items) |l| {
        const blank, _ = splitLine(l);
        if (blank.len > 0) {
            o.indent = blank;
            break;
        }
    }
    if (std.mem.indexOfScalar(u8, o.indent, ' ') != null and std.mem.indexOfScalar(u8, o.indent, '\t') != null)
        return error.MixedIndent;
    try o.nodes.append(gpa, .{ .text = "", .level = 0, .parent = -1 });
    var parent: i32 = 0;
    var prev: usize = 0;
    for (lines.items, 0..) |l, i| {
        const blank, const content = splitLine(l);
        const cur = blank.len / o.indent.len;
        if (cur * o.indent.len != blank.len) {
            bad_line.* = i;
            return error.InvalidIndent;
        }
        if (cur > prev) {
            parent = @intCast(i);
        } else if (cur < prev) {
            parent = -1;
            var k: usize = o.nodes.items.len;
            while (k > 0) {
                k -= 1;
                if (o.nodes.items[k].level == cur) {
                    parent = @intCast(k);
                    break;
                }
            }
        }
        prev = cur;
        try o.nodes.append(gpa, .{ .text = content, .level = cur + 1, .parent = parent });
    }
    return o;
}

const Ctx = struct { o: *const Outline, desc: bool };

fn lessKid(ctx: Ctx, a: usize, b: usize) bool {
    const c = std.mem.order(u8, ctx.o.nodes.items[a].text, ctx.o.nodes.items[b].text);
    return if (ctx.desc) c == .gt else c == .lt;
}

// mode: 0 as given, 1 ascending, 2 descending
fn render(gpa: std.mem.Allocator, w: *std.Io.Writer, o: *const Outline, n: usize, mode: u8) !void {
    for (0..o.nodes.items[n].level) |_| try w.writeAll(o.indent);
    try w.print("{s}\n", .{o.nodes.items[n].text});
    var kids: std.ArrayList(usize) = .empty;
    defer kids.deinit(gpa);
    for (o.nodes.items, 0..) |c, i| {
        if (c.parent == @as(i32, @intCast(n))) try kids.append(gpa, i);
    }
    if (mode != 0) std.mem.sort(usize, kids.items, Ctx{ .o = o, .desc = mode == 2 }, lessKid);
    for (kids.items) |k| try render(gpa, w, o, k, mode);
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.arena.allocator();
    var bad: usize = 0;

    const spaces = try parse(gpa, "\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon", &bad);
    const tabs = try parse(gpa, "\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon", &bad);
    const titles = [_][]const u8{ "Given the text containing", "The ascending sorted text is: ", "The descending sorted text is: " };
    const kinds = [_][]const u8{ "spaces", "tabs" };
    for ([_]*const Outline{ &spaces, &tabs }, 0..) |o, k| {
        for (0..3) |m| {
            if (m == 0) try w.print("{s} {s}: ", .{ titles[0], kinds[k] }) else try w.writeAll(titles[m]);
            try render(gpa, w, o, 0, @intCast(m));
            try w.writeAll("\n");
        }
    }

    const bad_texts = [_][]const u8{
        "\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu",
        "\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon",
    };
    const which = [_][]const u8{ "first", "second" };
    for (bad_texts, 0..) |t, i| {
        try w.print("Trying to parse the {s} bad outline:\n", .{which[i]});
        if (parse(gpa, t, &bad)) |_| {} else |err| switch (err) {
            error.MixedIndent => try w.writeAll("Error: Mixed tabs and spaces are not allowed\n"),
            error.InvalidIndent => try w.print("Error: Invalid indentation on line {d}\n", .{bad}),
            error.OutOfMemory => return err,
        }
    }
    try w.flush();
}
