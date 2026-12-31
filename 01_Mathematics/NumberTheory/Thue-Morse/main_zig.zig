// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Updated for Zig 0.17 (std.Io writer); the parity function is the RC one, applied to the first 1, 2, 4, ... 64 terms.
const std = @import("std");

fn thueMorse(comptime T: type, n: T) bool {
    var r = n;
    var s: u8 = @sizeOf(T);
    
    while (s > 0) : (s >>= 1) r ^= std.math.shr(T, r, s);
    return r & 1 == 1;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const stdout = &fw.interface;
    var len: usize = 1;
    while (len <= 64) : (len *= 2) {
        for (0..len) |n|
            try stdout.writeByte(if (thueMorse(@TypeOf(n), n)) '1' else '0');
        try stdout.writeByte('\n');
    }
    try stdout.flush();
}
