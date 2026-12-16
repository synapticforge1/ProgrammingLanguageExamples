// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (unmanaged ArrayList, std.Io writer). See ATTRIBUTION.md.
// The stack is printed as main_py does: a list of floats in Python's repr ({d} is the shortest text, ".0" is added to whole numbers).
const std = @import("std");

fn rpn(text: []const u8, allocator: std.mem.Allocator, w: *std.Io.Writer) !f64 {
    var tokens = std.mem.splitScalar(u8, text, ' ');
    var stack: std.ArrayList(f64) = .empty;
    defer stack.deinit(allocator);

    while (tokens.next()) |token| {
        if (token.len == 0) continue;

        try w.print("{s} [", .{token});

        if (std.fmt.parseFloat(f64, token)) |num| {
            try stack.append(allocator, num);
        } else |_| {
            if (stack.items.len < 2) {
                return error.NotEnoughOperands;
            }

            const b = stack.pop().?;
            const a = stack.pop().?;

            if (std.mem.eql(u8, token, "+")) {
                try stack.append(allocator, a + b);
            } else if (std.mem.eql(u8, token, "-")) {
                try stack.append(allocator, a - b);
            } else if (std.mem.eql(u8, token, "*")) {
                try stack.append(allocator, a * b);
            } else if (std.mem.eql(u8, token, "/")) {
                try stack.append(allocator, a / b);
            } else if (std.mem.eql(u8, token, "^")) {
                try stack.append(allocator, std.math.pow(f64, a, b));
            } else {
                std.debug.panic("unknown operator {s}", .{token});
            }
        }
        for (stack.items, 0..) |v, i| {
            if (i > 0) try w.writeAll(", ");
            var buf: [64]u8 = undefined;
            const s = try std.fmt.bufPrint(&buf, "{d}", .{v});
            try w.writeAll(s);
            if (std.mem.indexOfScalar(u8, s, '.') == null) try w.writeAll(".0");
        }
        try w.writeAll("]\n");
    }

    return if (stack.items.len > 0) stack.pop().? else 0.0;
}

pub fn main(init: std.process.Init) !void {
    const text = "3 4 2 * 1 5 - 2 3 ^ ^ / +";

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    _ = try rpn(text, init.gpa, w);
    try w.flush();
}
