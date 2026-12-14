// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Rep = struct { key: []const u8, val: []const u8 };

// Two-letter keys come first so "ch" is found before "c" (same order as main_py.py).
const rep = [_]Rep{
    .{ .key = "ch", .val = "χ" }, .{ .key = "th", .val = "θ" }, .{ .key = "ps", .val = "ψ" }, .{ .key = "ph", .val = "φ" },
    .{ .key = "Ch", .val = "Χ" }, .{ .key = "Th", .val = "Θ" }, .{ .key = "Ps", .val = "Ψ" }, .{ .key = "Ph", .val = "Φ" },
    .{ .key = "ee", .val = "η" }, .{ .key = "ck", .val = "κ" }, .{ .key = "rh", .val = "ρ" }, .{ .key = "kh", .val = "χ" },
    .{ .key = "Kh", .val = "Χ" }, .{ .key = "oo", .val = "ω" },
    .{ .key = "a", .val = "α" }, .{ .key = "b", .val = "β" }, .{ .key = "c", .val = "κ" }, .{ .key = "d", .val = "δ" },
    .{ .key = "e", .val = "ε" }, .{ .key = "f", .val = "φ" }, .{ .key = "g", .val = "γ" }, .{ .key = "h", .val = "η" },
    .{ .key = "i", .val = "ι" }, .{ .key = "j", .val = "ι" }, .{ .key = "k", .val = "κ" }, .{ .key = "l", .val = "λ" },
    .{ .key = "m", .val = "μ" }, .{ .key = "n", .val = "ν" }, .{ .key = "o", .val = "ο" }, .{ .key = "p", .val = "π" },
    .{ .key = "q", .val = "κ" }, .{ .key = "r", .val = "ρ" }, .{ .key = "s", .val = "σ" }, .{ .key = "t", .val = "τ" },
    .{ .key = "u", .val = "υ" }, .{ .key = "v", .val = "β" }, .{ .key = "w", .val = "ω" }, .{ .key = "x", .val = "ξ" },
    .{ .key = "y", .val = "υ" }, .{ .key = "z", .val = "ζ" },
    .{ .key = "D", .val = "Δ" }, .{ .key = "F", .val = "Φ" }, .{ .key = "G", .val = "Γ" }, .{ .key = "J", .val = "Ι" },
    .{ .key = "L", .val = "Λ" }, .{ .key = "P", .val = "Π" }, .{ .key = "Q", .val = "Κ" }, .{ .key = "R", .val = "Ρ" },
    .{ .key = "S", .val = "Σ" }, .{ .key = "Y", .val = "Υ" }, .{ .key = "W", .val = "Ω" }, .{ .key = "X", .val = "Ξ" },
    .{ .key = "A", .val = "Α" }, .{ .key = "B", .val = "Β" }, .{ .key = "C", .val = "Κ" }, .{ .key = "E", .val = "Ε" },
    .{ .key = "H", .val = "Η" }, .{ .key = "I", .val = "Ι" }, .{ .key = "K", .val = "Κ" }, .{ .key = "M", .val = "Μ" },
    .{ .key = "N", .val = "Ν" }, .{ .key = "O", .val = "Ο" }, .{ .key = "T", .val = "Τ" }, .{ .key = "U", .val = "Υ" },
    .{ .key = "V", .val = "Β" }, .{ .key = "Z", .val = "Ζ" },
};

fn isLetter(c: u8) bool {
    return (c >= 'a' and c <= 'z') or (c >= 'A' and c <= 'Z');
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const english =
        "I was looking at some rhododendrons in my back garden,\n" ++
        "dressed in my khaki shorts, when the telephone rang.\n" ++
        "As I answered it, I cheerfully glimpsed that the July sun\n" ++
        "caused a fragment of black pine wax to ooze on the velvet quilt\n" ++
        "laying in my patio.";

    var pos: usize = 0;
    outer: while (pos < english.len) {
        for (rep) |r| {
            if (std.mem.startsWith(u8, english[pos..], r.key)) {
                // a final s (not followed by a letter) becomes the final sigma
                const next_is_letter = pos + 1 < english.len and isLetter(english[pos + 1]);
                if (std.mem.eql(u8, r.key, "s") and !next_is_letter) {
                    try w.writeAll("ς");
                } else {
                    try w.writeAll(r.val);
                }
                pos += r.key.len;
                continue :outer;
            }
        }
        try w.writeByte(english[pos]);
        pos += 1;
    }
    try w.writeByte('\n');
    try w.flush();
}
