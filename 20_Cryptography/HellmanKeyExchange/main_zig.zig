// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
const std = @import("std");

fn modPow(base0: u64, exp0: u64, mod: u64) u64 {
    var base = base0 % mod;
    var exp = exp0;
    var res: u64 = 1;
    while (exp > 0) {
        if (exp % 2 == 1) res = (res * base) % mod;
        base = (base * base) % mod;
        exp /= 2;
    }
    return res;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // Publicly shared prime (p) and generator (g)
    const p: u64 = 23;
    const g: u64 = 5;

    // Alice's private key (a) and public key (A = g^a mod p)
    const a_private: u64 = 6;
    const a_public = modPow(g, a_private, p);

    // Bob's private key (b) and public key (B = g^b mod p)
    const b_private: u64 = 15;
    const b_public = modPow(g, b_private, p);

    // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
    const alice_secret = modPow(b_public, a_private, p);
    const bob_secret = modPow(a_public, b_private, p);

    try w.print("Alice's Secret: {d}\n", .{alice_secret});
    try w.print("Bob's Secret: {d}\n", .{bob_secret});
    try w.flush();
}
