// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: u64 becomes u192 (Zig's arbitrary-width integer; the 50-digit case needs 167 bits and the
// shift-and-add multiplication keeps every sum below 2^168), the Zig 0.17 output API, and the output of main_py.py.
const std = @import("std");

const Big = u192;

const Pair = struct {
    n: []const u8,
    p: []const u8,
};

const Solution = struct {
    root1: Big,
    root2: Big,
    is_square: bool,
};

fn parseDec(s: []const u8) Big {
    var r: Big = 0;
    for (s) |c| r = r * 10 + (c - '0');
    return r;
}

fn multiplyModulus(a: Big, b: Big, modulus: Big) Big {
    var a_mod = a % modulus;
    var b_mod = b % modulus;

    if (b_mod < a_mod) {
        const temp = a_mod;
        a_mod = b_mod;
        b_mod = temp;
    }

    var result: Big = 0;
    var a_temp = a_mod;
    var b_temp = b_mod;

    while (a_temp > 0) {
        if (a_temp % 2 == 1) {
            result = (result + b_temp) % modulus;
        }
        b_temp = (b_temp << 1) % modulus;
        a_temp >>= 1;
    }
    return result;
}

fn powerModulus(base: Big, exponent: Big, modulus: Big) Big {
    if (modulus == 1) {
        return 0;
    }

    var base_mod = base % modulus;
    var result: Big = 1;
    var exp = exponent;

    while (exp > 0) {
        if ((exp & 1) == 1) {
            result = multiplyModulus(result, base_mod, modulus);
        }
        base_mod = multiplyModulus(base_mod, base_mod, modulus);
        exp >>= 1;
    }
    return result;
}

fn legendre(a: Big, p: Big) Big {
    return powerModulus(a, (p - 1) / 2, p);
}

fn tonelliShanks(n: Big, p: Big) Solution {
    if (legendre(n, p) != 1) {
        return Solution{ .root1 = 0, .root2 = 0, .is_square = false };
    }

    // Factor out powers of 2 from p - 1
    var q = p - 1;
    var s: u64 = 0;
    while (q % 2 == 0) {
        q /= 2;
        s += 1;
    }

    if (s == 1) {
        const result = powerModulus(n, (p + 1) / 4, p);
        return Solution{ .root1 = result, .root2 = p - result, .is_square = true };
    }

    // Find a non-square z such as ( z | p ) = -1
    var z: Big = 2;
    while (legendre(z, p) != p - 1) {
        z += 1;
    }

    var c = powerModulus(z, q, p);
    var t = powerModulus(n, q, p);
    var m = s;
    var result = powerModulus(n, (q + 1) >> 1, p);

    while (t != 1) {
        var i: u64 = 1;
        var z_temp = multiplyModulus(t, t, p);
        while (z_temp != 1 and i < m - 1) {
            i += 1;
            z_temp = multiplyModulus(z_temp, z_temp, p);
        }
        const b = powerModulus(c, @as(Big, 1) << @as(u8, @intCast(m - i - 1)), p);
        c = multiplyModulus(b, b, p);
        t = multiplyModulus(t, c, p);
        m = i;
        result = multiplyModulus(result, b, p);
    }

    return Solution{ .root1 = result, .root2 = p - result, .is_square = true };
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const stdout = &fw.interface;

    const tests = [_]Pair{
        .{ .n = "10", .p = "13" },
        .{ .n = "56", .p = "101" },
        .{ .n = "1030", .p = "10009" },
        .{ .n = "44402", .p = "100049" },
        .{ .n = "665820697", .p = "1000000009" },
        .{ .n = "881398088036", .p = "1000000000039" },
        .{ .n = "41660815127637347468140745042827704103445750172002", .p = "100000000000000000000000000000000000000000000000577" },
    };

    for (tests) |my_test| {
        const n = parseDec(my_test.n);
        const p = parseDec(my_test.p);
        const solution = tonelliShanks(n, p);
        try stdout.print("n = {d} p = {d}\n", .{ n, p });
        if (solution.is_square) {
            try stdout.print("\t  roots : {d} {d}\n", .{ solution.root1, solution.root2 });
        } else {
            try stdout.print("\t  no solution exists\n", .{});
        }
    }
    try stdout.flush();
}
