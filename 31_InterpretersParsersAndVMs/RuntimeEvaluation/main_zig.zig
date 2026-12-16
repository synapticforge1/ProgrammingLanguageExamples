// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no Zig solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
const std = @import("std");

const Evaluator = struct {
    s: []const u8,
    a: i32,
    b: i32,
    pos: usize = 0,

    fn peek(self: *Evaluator) u8 {
        while (self.pos < self.s.len and self.s[self.pos] == ' ') self.pos += 1;
        return if (self.pos < self.s.len) self.s[self.pos] else 0;
    }

    fn unary(self: *Evaluator) anyerror!i32 {
        const c = self.peek();
        if (c == '-') {
            self.pos += 1;
            return -(try self.unary());
        }
        if (c >= '0' and c <= '9') {
            var n: i32 = 0;
            while (self.pos < self.s.len and self.s[self.pos] >= '0' and self.s[self.pos] <= '9') {
                n = n * 10 + @as(i32, self.s[self.pos] - '0');
                self.pos += 1;
            }
            return n;
        }
        if (c >= 'a' and c <= 'z') {
            const start = self.pos;
            while (self.pos < self.s.len and self.s[self.pos] >= 'a' and self.s[self.pos] <= 'z') self.pos += 1;
            const name = self.s[start..self.pos];
            if (std.mem.eql(u8, name, "abs")) {
                if (self.peek() != '(') return error.ExpectedOpenParen;
                self.pos += 1;
                const v = try self.expr();
                if (self.peek() != ')') return error.ExpectedCloseParen;
                self.pos += 1;
                return if (v < 0) -v else v;
            }
            if (std.mem.eql(u8, name, "a")) return self.a;
            if (std.mem.eql(u8, name, "b")) return self.b;
            return error.UnknownName;
        }
        return error.UnexpectedCharacter;
    }

    fn expr(self: *Evaluator) anyerror!i32 {
        var v = try self.unary();
        while (self.peek() == '*') {
            self.pos += 1;
            v *= try self.unary();
        }
        return v;
    }

    fn run(self: *Evaluator) !i32 {
        const v = try self.expr();
        if (self.peek() != 0) return error.TrailingInput;
        return v;
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a: i32 = -5;
    const b: i32 = 7;
    var e = Evaluator{ .s = "abs(a * b)", .a = a, .b = b };
    try w.print("{d}\n", .{try e.run()});
    try w.flush();
}
