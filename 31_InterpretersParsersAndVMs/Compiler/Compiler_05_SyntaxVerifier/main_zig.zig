// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; an error replaces C's longjmp.
const std = @import("std");

const Parser = struct {
    src: []const u8, // the statement being checked
    pos: usize = 0, // current position in it
    w: *std.Io.Writer,

    const Failed = error{Failed};

    fn ch(p: *Parser, i: usize) u8 {
        return if (i < p.src.len) p.src[i] else 0;
    }

    fn at(p: *Parser, c: u8) bool {
        if (p.ch(p.pos) == c) {
            p.pos += 1;
            return true;
        }
        return false;
    }

    fn test_(p: *Parser, s: []const u8) bool {
        return std.mem.startsWith(u8, p.src[p.pos..], s) and !std.ascii.isAlphanumeric(p.ch(p.pos + s.len)) and p.ch(p.pos + s.len) != '_';
    }

    fn is(p: *Parser, s: []const u8) bool {
        if (p.test_(s)) {
            p.pos += s.len;
            return true;
        }
        return false;
    }

    fn fail(p: *Parser, message: []const u8) !void {
        try p.w.print("false  {s}\n", .{p.src});
        try p.w.splatByteAll(' ', p.pos + 7);
        try p.w.print("^ {s}\n", .{message});
        return Failed.Failed;
    }

    fn skipSpace(p: *Parser) void {
        while (p.ch(p.pos) == ' ' or (p.ch(p.pos) >= 9 and p.ch(p.pos) <= 13)) p.pos += 1;
    }

    fn expr(p: *Parser, level: u32) anyerror!void {
        p.skipSpace();
        if (p.at('(')) {
            try p.expr(0);
            if (!p.at(')')) try p.fail("missing close paren");
        } else if (level <= 4 and p.is("not")) {
            try p.expr(6);
        } else if (p.test_("or") or p.test_("and") or p.test_("not")) {
            try p.fail("expected a primary, found an operator");
        } else if (std.ascii.isDigit(p.ch(p.pos))) {
            while (std.ascii.isDigit(p.ch(p.pos))) p.pos += 1;
        } else if (std.ascii.isAlphabetic(p.ch(p.pos))) {
            while (std.ascii.isAlphanumeric(p.ch(p.pos)) or p.ch(p.pos) == '_') p.pos += 1;
        } else {
            try p.fail("expected a primary");
        }

        while (true) { // then look for zero or more valid following operators
            p.skipSpace();
            if (level <= 2 and p.is("or")) {
                try p.expr(3);
            } else if (level <= 3 and p.is("and")) {
                try p.expr(4);
            } else if (level <= 4 and (p.at('=') or p.at('<'))) {
                try p.expr(5);
            } else if (level == 5 and (p.ch(p.pos) == '=' or p.ch(p.pos) == '<')) {
                try p.fail("non-associative");
            } else if (level <= 6 and (p.at('+') or p.at('-'))) {
                try p.expr(7);
            } else if (level <= 7 and (p.at('*') or p.at('/'))) {
                try p.expr(8);
            } else {
                break;
            }
        }
    }

    fn parse(p: *Parser) !void {
        p.expr(0) catch |e| switch (e) {
            Failed.Failed => return,
            else => return e,
        };
        if (p.pos < p.src.len) {
            p.fail("unexpected character following valid parse") catch |e| switch (e) {
                Failed.Failed => return,
                else => return e,
            };
        }
        try p.w.print(" true  {s}\n", .{p.src});
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const path = if (args.len > 1) args[1] else "rsc/input.txt";
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, path, gpa, .unlimited);
    defer gpa.free(text);

    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        if (line.len == 0) continue;
        var p: Parser = .{ .src = line, .w = w };
        try p.parse();
    }
    try w.flush();
}
