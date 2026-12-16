// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no Zig solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Node = struct {
    op: u8, // 'n' for a number leaf
    value: f64,
    left: usize,
    right: usize,
};

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
fn stackPrec(op: u8) i32 {
    return if (op == '(') 0 else if (op == '+' or op == '-') 2 else 3;
}

// precedence an arriving operator reduces against (index 2 of main_py's tuple)
fn arrivePrec(op: u8) i32 {
    return if (op == '(') 8 else if (op == '+' or op == '-') 2 else 3;
}

const Yaccer = struct {
    nodes: [64]Node = undefined, // the AST nodes live in this arena; nodestak holds indexes
    nnodes: usize = 0,
    operstak: [64]u8 = undefined,
    nops: usize = 0,
    nodestak: [64]usize = undefined,
    nstak: usize = 0,
    expect_value: bool = true, // state1 (a value or open paren) versus state2 (an operator or close paren)
    out: *std.Io.Writer,

    fn addNode(self: *Yaccer, n: Node) usize {
        self.nodes[self.nnodes] = n;
        self.nnodes += 1;
        return self.nnodes - 1;
    }

    fn v(self: *Yaccer, val_strg: []const u8) !void {
        if (!self.expect_value) return self.syntaxErr(val_strg);
        const f = try std.fmt.parseFloat(f64, val_strg);
        self.nodestak[self.nstak] = self.addNode(.{ .op = 'n', .value = f, .left = 0, .right = 0 });
        self.nstak += 1;
        self.expect_value = false;
    }

    fn o(self: *Yaccer, operchar: u8) !void {
        if (self.expect_value) return self.syntaxErr(&[_]u8{operchar});
        self.redeuce(arrivePrec(operchar));
        self.operstak[self.nops] = operchar;
        self.nops += 1;
        self.expect_value = true;
    }

    fn po(self: *Yaccer, operchar: u8) !void {
        if (!self.expect_value) return self.syntaxErr(&[_]u8{operchar});
        self.redeuce(arrivePrec(operchar));
        self.operstak[self.nops] = operchar;
        self.nops += 1;
        self.expect_value = true;
    }

    fn syntaxErr(self: *Yaccer, char: []const u8) !void {
        try self.out.print("parse error - near operator \"{s}\"\n", .{char});
    }

    fn pc(self: *Yaccer, operchar: u8) !void {
        if (self.expect_value) return self.syntaxErr(&[_]u8{operchar});
        self.redeuce(1);
        if (self.nops > 0) {
            self.nops -= 1; // pop off open parenthesis
        } else {
            try self.out.print("Error - no open parenthesis matches close parens.\n", .{});
        }
        self.expect_value = false;
    }

    fn end(self: *Yaccer) usize {
        self.redeuce(0);
        self.nstak -= 1;
        return self.nodestak[self.nstak];
    }

    fn redeuce(self: *Yaccer, precidence: i32) void {
        while (self.nops > 0) {
            const tail_oper = self.operstak[self.nops - 1];
            if (stackPrec(tail_oper) < precidence) break;
            self.nops -= 1;
            const vrgt = self.nodestak[self.nstak - 1];
            const vlft = self.nodestak[self.nstak - 2];
            self.nstak -= 2;
            self.nodestak[self.nstak] = self.addNode(.{ .op = tail_oper, .value = 0, .left = vlft, .right = vrgt });
            self.nstak += 1;
        }
    }

    fn eval(self: *const Yaccer, idx: usize) f64 {
        const n = self.nodes[idx];
        if (n.op == 'n') return n.value;
        const a = self.eval(n.left);
        const b = self.eval(n.right);
        return switch (n.op) {
            '+' => a + b,
            '-' => a - b,
            '*' => a * b,
            else => a / b,
        };
    }
};

fn lex(exprssn: []const u8, p: *Yaccer) !usize {
    var bgn: ?usize = null;
    var cp: usize = 0;
    var i: usize = 0;
    while (i < exprssn.len) : (i += 1) {
        const c = exprssn[i];
        cp = i;
        if (std.mem.indexOfScalar(u8, "+-/*()", c) != null) {
            if (bgn) |b| {
                try p.v(exprssn[b..cp]);
                bgn = null;
            }
            if (c == '(') {
                try p.po(c);
            } else if (c == ')') {
                try p.pc(c);
            } else {
                try p.o(c);
            }
        } else if (c == ' ' or c == '\t') {
            if (bgn) |b| {
                try p.v(exprssn[b..cp]);
                bgn = null;
            }
        } else if (c >= '0' and c <= '9') {
            if (bgn == null) bgn = cp;
        } else {
            try p.out.print("Invalid character in expression\n", .{});
            if (bgn) |b| {
                try p.v(exprssn[b..cp]);
                bgn = null;
            }
        }
    }
    if (bgn) |b| {
        try p.v(exprssn[b..exprssn.len]);
        bgn = null;
    }
    return p.end();
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const expr = "(1+3)*7";
    var yacc = Yaccer{ .out = w };
    const ast_tree = try lex(expr, &yacc);
    const result = yacc.eval(ast_tree);
    if (result == @floor(result)) {
        try w.print("{s} = {d}\n", .{ expr, @as(i64, @intFromFloat(result)) });
    } else {
        try w.print("{s} = {d}\n", .{ expr, result });
    }
    try w.flush();
}
