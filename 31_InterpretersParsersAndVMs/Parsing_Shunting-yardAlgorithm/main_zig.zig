// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (unmanaged ArrayList, std.Io writer) and the shared output. See ATTRIBUTION.md.
const std = @import("std");
const Allocator = std.mem.Allocator;

const Number = f64;

const Operator = struct {
    token: u8,
    operation: *const fn (Number, Number) Number,
    precedence: u8,
    is_left_associative: bool,

    fn apply(self: Operator, x: Number, y: Number) Number {
        return self.operation(x, y);
    }
};

const Token = union(enum) {
    digit: Number,
    operator: Operator,
    left_paren,
    right_paren,
};

fn opAdd(x: Number, y: Number) Number { return x + y; }
fn opSub(x: Number, y: Number) Number { return x - y; }
fn opMul(x: Number, y: Number) Number { return x * y; }
fn opDiv(x: Number, y: Number) Number { return x / y; }
fn opPow(x: Number, y: Number) Number { return std.math.pow(Number, x, y); }

fn makeOperator(
    token: u8,
    precedence: u8,
    is_left_associative: bool,
    operation: *const fn (Number, Number) Number,
) Token {
    return .{ .operator = .{
        .token = token,
        .operation = operation,
        .precedence = precedence,
        .is_left_associative = is_left_associative,
    } };
}

fn lexToken(c: u8) error{InvalidCharacter}!Token {
    return switch (c) {
        '0'...'9' => .{ .digit = @floatFromInt(c - '0') },
        '+' => makeOperator('+', 1, true,  &opAdd),
        '-' => makeOperator('-', 1, true,  &opSub),
        '*' => makeOperator('*', 2, true,  &opMul),
        '/' => makeOperator('/', 2, true,  &opDiv),
        '^' => makeOperator('^', 3, false, &opPow),
        '(' => .left_paren,
        ')' => .right_paren,
        else => error.InvalidCharacter,
    };
}

fn lex(allocator: Allocator, input: []const u8) !std.ArrayList(Token) {
    var tokens: std.ArrayList(Token) = .empty;
    errdefer tokens.deinit(allocator);
    for (input) |c| {
        if (std.ascii.isWhitespace(c)) continue;
        try tokens.append(allocator, try lexToken(c));
    }
    return tokens;
}

// ── display helpers ───────────────────────────────────────────────────────────

fn showAll(allocator: Allocator, tokens: []const Token) ![]const u8 {
    var buf: std.ArrayList(u8) = .empty;
    for (tokens, 0..) |tok, i| {
        if (i != 0) try buf.append(allocator, ' ');
        switch (tok) {
            .digit      => |n| try buf.print(allocator, "{d}", .{n}),
            .operator   => |op| try buf.append(allocator, op.token),
            .left_paren  => try buf.append(allocator, '('),
            .right_paren => try buf.append(allocator, ')'),
        }
    }
    return buf.items;
}

// The steps: token, action, RPN output, operator stack, notes.
const Row = [5][]const u8;
const Table = std.ArrayList(Row);

fn row(
    allocator: Allocator,
    table: *Table,
    v: []const u8,
    action: []const u8,
    note: []const u8,
    output: []const Token,
    operators: []const Token,
) !void {
    try table.append(allocator, .{
        v,
        action,
        try showAll(allocator, output),
        try showAll(allocator, operators),
        note,
    });
}

fn tiltUntil(
    allocator: Allocator,
    operators: *std.ArrayList(Token),
    output: *std.ArrayList(Token),
    stop: std.meta.Tag(Token),
    table: *Table,
    v: *[]const u8,
    note: *[]const u8,
) !bool {
    while (operators.items.len > 0) {
        const tok = operators.pop().?;
        if (std.meta.activeTag(tok) == stop) return true;
        try output.append(allocator, tok);
        try row(allocator, table, v.*, "(Pop op)", note.*, output.items, operators.items);
        v.* = "";
        note.* = "";
    }
    return false;
}

fn shuntingYard(allocator: Allocator, tokens: []const Token, table: *Table) !std.ArrayList(Token) {
    var output: std.ArrayList(Token) = .empty;
    var operators: std.ArrayList(Token) = .empty;

    for (tokens) |token| {
        var v: []const u8 = try showAll(allocator, &.{token});
        switch (token) {
            .digit      => {
                try output.append(allocator, token);
                try row(allocator, table, v, "Add number to output", "", output.items, operators.items);
            },
            .left_paren => {
                try operators.append(allocator, token);
                try row(allocator, table, v, "Push op token to stack", "", output.items, operators.items);
            },
            .operator   => |op| {
                var note: []const u8 = "Pop ops from stack to output";
                while (operators.items.len > 0) {
                    switch (operators.getLast()) {
                        .left_paren => break,
                        .operator   => |top| {
                            const same_prec_left = (top.precedence == op.precedence and
                                                    op.is_left_associative);
                            if (top.precedence > op.precedence or same_prec_left) {
                                try output.append(allocator, operators.pop().?);
                                try row(allocator, table, v, "(Pop op)", note, output.items, operators.items);
                                v = "";
                                note = "";
                            } else break;
                        },
                        else => unreachable,
                    }
                }
                try operators.append(allocator, token);
                try row(allocator, table, v, "Push op token to stack", "", output.items, operators.items);
            },
            .right_paren => {
                var note: []const u8 = "Pop ops from stack to output";
                if (!try tiltUntil(allocator, &operators, &output, .left_paren, table, &v, &note))
                    return error.MismatchedRightParen;
                try row(allocator, table, v, "(Pop & discard \"(\")", note, output.items, operators.items);
                try row(allocator, table, v, "Discard \")\"", "", output.items, operators.items);
            },
        }
    }

    var v: []const u8 = "";
    var note: []const u8 = "Drain stack to output";
    if (try tiltUntil(allocator, &operators, &output, .left_paren, table, &v, &note))
        return error.MismatchedLeftParen;

    std.debug.assert(operators.items.len == 0);
    return output;
}

fn calculate(postfix: []const Token, allocator: Allocator) !Number {
    var stack: std.ArrayList(Number) = .empty;
    defer stack.deinit(allocator);

    for (postfix) |token| {
        switch (token) {
            .digit    => |n|  try stack.append(allocator, n),
            .operator => |op| {
                if (stack.items.len < 2) return error.MissingOperand;
                const y = stack.pop().?;
                const x = stack.pop().?;
                try stack.append(allocator, op.apply(x, y));
            },
            else => unreachable,
        }
    }

    std.debug.assert(stack.items.len == 1);
    return stack.pop().?;
}

fn spaces(w: *std.Io.Writer, n: usize) !void {
    try w.splatByteAll(' ', n);
}

// ── entry point ───────────────────────────────────────────────────────────────

pub fn main(init: std.process.Init) !void {
    const ally = init.arena.allocator();
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const input = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
    try w.print("For infix expression: '{s}'\n\n", .{input});

    var table: Table = .empty;
    try table.append(ally, .{ "TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES" });

    var infix = try lex(ally, input);
    defer infix.deinit(ally);

    var postfix = try shuntingYard(ally, infix.items, &table);
    defer postfix.deinit(ally);

    var widths: [5]usize = .{ 0, 0, 0, 0, 0 };
    for (table.items) |r| {
        for (r, 0..) |c, i| widths[i] = @max(widths[i], c.len);
    }
    for (table.items[0], 0..) |c, i| {
        const pad = widths[i] - c.len;
        if (i > 0) try w.writeByte(' ');
        try spaces(w, pad / 2);
        try w.writeAll(c);
        try spaces(w, pad - pad / 2);
    }
    try w.writeByte('\n');
    for (table.items[1..]) |r| {
        for (r, 0..) |c, i| {
            if (i > 0) try w.writeByte(' ');
            try w.writeAll(c);
            try spaces(w, widths[i] - c.len);
        }
        try w.writeByte('\n');
    }
    try w.print("\n The final output RPN is: '{s}'\n", .{try showAll(ally, postfix.items)});
    try w.flush();
}
