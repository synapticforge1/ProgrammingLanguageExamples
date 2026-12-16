// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
const std = @import("std");

const Binding = struct { name: []const u8, value: i64 };

const Parser = struct {
    s: []const u8,
    pos: usize = 0,
    env: []const Binding,

    fn skip(self: *Parser) void {
        while (self.pos < self.s.len and self.s[self.pos] == ' ') self.pos += 1;
    }

    fn isAlpha(c: u8) bool {
        return std.ascii.isAlphabetic(c) or c == '_';
    }

    fn parseAtom(self: *Parser) i64 {
        self.skip();
        if (self.pos < self.s.len and std.ascii.isDigit(self.s[self.pos])) {
            var v: i64 = 0;
            while (self.pos < self.s.len and std.ascii.isDigit(self.s[self.pos])) : (self.pos += 1) {
                v = v * 10 + (self.s[self.pos] - '0');
            }
            return v;
        }
        if (self.pos < self.s.len and isAlpha(self.s[self.pos])) {
            const start = self.pos;
            while (self.pos < self.s.len and (isAlpha(self.s[self.pos]) or std.ascii.isDigit(self.s[self.pos]))) self.pos += 1;
            const name = self.s[start..self.pos];
            for (self.env) |b| {
                if (std.mem.eql(u8, b.name, name)) return b.value;
            }
            @panic("unbound name");
        }
        if (self.pos < self.s.len and self.s[self.pos] == '(') {
            self.pos += 1;
            const v = self.parsePower();
            self.skip();
            if (self.pos >= self.s.len or self.s[self.pos] != ')') @panic("expected )");
            self.pos += 1;
            return v;
        }
        @panic("syntax error");
    }

    // power := atom [ "**" power ]   (right associative)
    fn parsePower(self: *Parser) i64 {
        const base = self.parseAtom();
        self.skip();
        if (std.mem.startsWith(u8, self.s[self.pos..], "**")) {
            self.pos += 2;
            const e = self.parsePower();
            var r: i64 = 1;
            var i: i64 = 0;
            while (i < e) : (i += 1) r *= base;
            return r;
        }
        return base;
    }
};

fn evalIn(code: []const u8, env: []const Binding) i64 {
    var p = Parser{ .s = code, .env = env };
    const v = p.parsePower();
    p.skip();
    if (p.pos != code.len) @panic("trailing input");
    return v;
}

fn evalWithX(code: []const u8, a: i64, b: i64) i64 {
    return evalIn(code, &.{.{ .name = "x", .value = b }}) - evalIn(code, &.{.{ .name = "x", .value = a }});
}

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("{d}\n", .{evalWithX("2 ** x", 3, 5)});
    try w.flush();
}
