// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no eval, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
const std = @import("std");

const Evaluator = struct {
    text: []const u8,
    env: *const [256]u8,
    pos: usize = 0,

    fn peek(self: *Evaluator) u8 {
        while (self.pos < self.text.len and self.text[self.pos] == ' ') self.pos += 1;
        return if (self.pos < self.text.len) self.text[self.pos] else 0;
    }

    fn parseOr(self: *Evaluator) u8 {
        var v = self.parseXor();
        while (self.peek() == '|') {
            self.pos += 1;
            v |= self.parseXor();
        }
        return v;
    }

    fn parseXor(self: *Evaluator) u8 {
        var v = self.parseAnd();
        while (self.peek() == '^') {
            self.pos += 1;
            v ^= self.parseAnd();
        }
        return v;
    }

    fn parseAnd(self: *Evaluator) u8 {
        var v = self.parseAtom();
        while (self.peek() == '&') {
            self.pos += 1;
            v &= self.parseAtom();
        }
        return v;
    }

    fn parseAtom(self: *Evaluator) u8 {
        const c = self.peek();
        self.pos += 1;
        if (c == '(') {
            const v = self.parseOr();
            _ = self.peek();
            self.pos += 1; // the closing parenthesis
            return v;
        }
        return self.env[c];
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var rbuf: [256]u8 = undefined;
    var fr: std.Io.File.Reader = .init(.stdin(), init.io, &rbuf);
    const r = &fr.interface;

    while (true) {
        try w.writeAll("\nBoolean expression: ");
        try w.flush();
        const line = (try r.takeDelimiter('\n')) orelse "";
        const bexp = std.mem.trim(u8, line, " \t\r\n");
        if (bexp.len == 0) break;
        var names: [26]u8 = undefined;
        var n: usize = 0;
        for (bexp) |c| {
            if (std.ascii.isAlphabetic(c) and std.mem.indexOfScalar(u8, names[0..n], c) == null) {
                names[n] = c;
                n += 1;
            }
        }
        try w.writeAll("\n");
        for (names[0..n], 0..) |c, i| {
            if (i > 0) try w.writeAll(" ");
            try w.print("{c}", .{c});
        }
        try w.print(" : {s}\n", .{bexp});
        var mask: usize = 0;
        while (mask < (@as(usize, 1) << @intCast(n))) : (mask += 1) {
            var env: [256]u8 = @splat(0);
            for (names[0..n], 0..) |c, i| {
                const v: u8 = @intCast((mask >> @intCast(n - 1 - i)) & 1);
                env[c] = v;
                if (i > 0) try w.writeAll(" ");
                try w.print("{d}", .{v});
            }
            var ev = Evaluator{ .text = bexp, .env = &env };
            try w.print(" : {d}\n", .{ev.parseOr()});
        }
    }
    try w.writeAll("\nThank you\n");
    try w.flush();
}
