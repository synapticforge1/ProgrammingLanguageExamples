// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
const std = @import("std");

const Trit = i8;

fn tNot(a: Trit) Trit {
    return -a;
}
fn tAnd(a: Trit, b: Trit) Trit {
    return @min(a, b);
}
fn tOr(a: Trit, b: Trit) Trit {
    return @max(a, b);
}
// exclusive-or: the negation of equivalence (the product)
fn tXor(a: Trit, b: Trit) Trit {
    return -(a * b);
}

// the operand form pads TRUE to five columns, as the other languages print it
fn pad(a: Trit) []const u8 {
    return if (a == 1) "TRUE " else if (a == -1) "FALSE" else "MAYBE";
}
fn res(a: Trit) []const u8 {
    return if (a == 1) "TRUE" else if (a == -1) "FALSE" else "MAYBE";
}

const Op = struct { name: []const u8, sym: []const u8, f: *const fn (Trit, Trit) Trit };

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const values = [_]Trit{ -1, 1, 0 };

    try w.print("\nTrit logical inverse, '~'\n", .{});
    for (values) |a| try w.print("  ~{s} = {s}\n", .{ pad(a), res(tNot(a)) });

    const ops = [_]Op{
        .{ .name = "and", .sym = "&", .f = &tAnd },
        .{ .name = "or", .sym = "|", .f = &tOr },
        .{ .name = "exclusive-or", .sym = "^", .f = &tXor },
    };
    for (ops) |op| {
        try w.print("\nTrit logical {s}, '{s}'\n", .{ op.name, op.sym });
        for (values) |a| {
            for (values) |b| {
                try w.print("  {s} {s} {s} = {s}\n", .{ pad(a), op.sym, pad(b), res(op.f(a, b)) });
            }
        }
    }
    try w.flush();
}
