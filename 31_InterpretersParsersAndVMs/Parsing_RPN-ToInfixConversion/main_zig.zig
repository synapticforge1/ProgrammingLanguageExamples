// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Entry = struct {
    prec: i32,
    expr: []const u8,
    rep: []const u8,
};

const nPrec = 9;

fn precOf(tok: []const u8) i32 {
    return switch (tok[0]) {
        '^' => 4,
        '*', '/' => 3,
        '+', '-' => 2,
        else => 0,
    };
}

fn parseRPN(alloc: std.mem.Allocator, w: *std.Io.Writer, e: []const u8) ![]const u8 {
    try w.print("TOKEN  STACK\n", .{});
    var stack: std.ArrayList(Entry) = .empty;
    var it = std.mem.tokenizeScalar(u8, e, ' ');
    while (it.next()) |tok| {
        const p = precOf(tok);
        if (p != 0 and tok.len == 1) {
            const rAssoc = tok[0] == '^';
            const rhs = stack.pop().?;
            const lhs = &stack.items[stack.items.len - 1];
            var l = lhs.expr;
            if (lhs.prec < p or (lhs.prec == p and rAssoc)) {
                l = try std.fmt.allocPrint(alloc, "({s})", .{l});
            }
            var r = rhs.expr;
            if (rhs.prec < p or (rhs.prec == p and !rAssoc)) {
                r = try std.fmt.allocPrint(alloc, "({s})", .{r});
            }
            lhs.rep = try std.fmt.allocPrint(alloc, "Node({s},'{s}',{s})", .{ rhs.rep, tok, lhs.rep });
            lhs.expr = try std.fmt.allocPrint(alloc, "{s} {s} {s}", .{ l, tok, r });
            lhs.prec = p;
        } else {
            try stack.append(alloc, .{ .prec = nPrec, .expr = tok, .rep = try std.fmt.allocPrint(alloc, "'{s}'", .{tok}) });
        }
        try w.print("{s: <7}[", .{tok});
        for (stack.items, 0..) |s, i| {
            if (i > 0) try w.print(", ", .{});
            try w.print("{s}", .{s.rep});
        }
        try w.print("]\n", .{});
    }
    return stack.items[0].expr;
}

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const tests = [_][]const u8{ "3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^" };
    for (tests, 0..) |t, i| {
        if (i > 0) try w.print("\n", .{});
        const result = try parseRPN(alloc, w, t);
        try w.print("Input:  {s}\n", .{t});
        try w.print("Output: {s}\n", .{result});
    }
    try w.flush();
}
