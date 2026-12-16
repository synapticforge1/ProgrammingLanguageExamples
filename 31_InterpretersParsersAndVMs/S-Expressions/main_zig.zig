// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no Zig solution); the tokenizer is written by hand instead of with a regex. Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Sexp = union(enum) {
    list: []Sexp,
    str: []const u8,
    int: i64,
    num: f64,
};

fn isSpace(c: u8) bool {
    return c == ' ' or (c >= 9 and c <= 13);
}

fn isDigit(c: u8) bool {
    return c >= '0' and c <= '9';
}

// -?\d+(\.\d+)?
fn isNumber(t: []const u8) bool {
    var i: usize = 0;
    if (i < t.len and t[i] == '-') i += 1;
    const d0 = i;
    while (i < t.len and isDigit(t[i])) i += 1;
    if (i == d0) return false;
    if (i == t.len) return true;
    if (t[i] != '.') return false;
    i += 1;
    const d1 = i;
    while (i < t.len and isDigit(t[i])) i += 1;
    return i > d1 and i == t.len;
}

fn parseSexp(a: std.mem.Allocator, s: []const u8) !Sexp {
    var stack: std.ArrayList(std.ArrayList(Sexp)) = .empty;
    var out: std.ArrayList(Sexp) = .empty;
    var i: usize = 0;
    while (i < s.len) {
        const c = s[i];
        if (isSpace(c)) {
            i += 1;
        } else if (c == '(') {
            try stack.append(a, out);
            out = .empty;
            i += 1;
        } else if (c == ')') {
            var parent = stack.pop() orelse return error.BadNesting;
            try parent.append(a, .{ .list = try out.toOwnedSlice(a) });
            out = parent;
            i += 1;
        } else if (c == '"' and std.mem.indexOfScalarPos(u8, s, i + 1, '"') != null) {
            const close = std.mem.indexOfScalarPos(u8, s, i + 1, '"').?;
            try out.append(a, .{ .str = s[i + 1 .. close] });
            i = close + 1;
        } else {
            var j = i;
            while (j < s.len and !isSpace(s[j]) and s[j] != '(' and s[j] != ')') j += 1;
            const tok = s[i..j];
            if (isNumber(tok)) {
                const v = try std.fmt.parseFloat(f64, tok);
                if (v == @trunc(v)) {
                    try out.append(a, .{ .int = @intFromFloat(v) });
                } else {
                    try out.append(a, .{ .num = v });
                }
            } else {
                try out.append(a, .{ .str = tok });
            }
            i = j;
        }
    }
    if (stack.items.len != 0) return error.BadNesting;
    return out.items[0];
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
fn reprSexp(w: *std.Io.Writer, e: Sexp) !void {
    switch (e) {
        .list => |xs| {
            try w.writeAll("[");
            for (xs, 0..) |x, k| {
                if (k > 0) try w.writeAll(", ");
                try reprSexp(w, x);
            }
            try w.writeAll("]");
        },
        .str => |s| try w.print("'{s}'", .{s}),
        .int => |n| try w.print("{d}", .{n}),
        .num => |d| try w.print("{d}", .{d}),
    }
}

fn printSexp(w: *std.Io.Writer, e: Sexp) !void {
    switch (e) {
        .list => |xs| {
            try w.writeAll("(");
            for (xs, 0..) |x, k| {
                if (k > 0) try w.writeAll(" ");
                try printSexp(w, x);
            }
            try w.writeAll(")");
        },
        .str => |s| {
            var quote = false;
            for (s) |ch| {
                if (isSpace(ch) or ch == '(' or ch == ')') quote = true;
            }
            if (quote) try w.print("\"{s}\"", .{s}) else try w.writeAll(s);
        },
        .int => |n| try w.print("{d}", .{n}),
        .num => |d| try w.print("{d}", .{d}),
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = init.arena.allocator();

    const sexp = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))";

    try w.writeAll("Input S-expression: '");
    for (sexp) |ch| {
        if (ch == '\n') try w.writeAll("\\n") else try w.writeAll(&[_]u8{ch});
    }
    try w.writeAll("'\n");
    const parsed = try parseSexp(a, sexp);
    try w.writeAll("\nParsed to Python: ");
    try reprSexp(w, parsed);
    try w.writeAll("\n\nThen back to: '");
    try printSexp(w, parsed);
    try w.writeAll("'\n");
    try w.flush();
}
