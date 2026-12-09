// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14). (Zig's own test blocks need `zig test`.)
const std = @import("std");

fn isPalindrome(s: []const u8) bool {
    var i: usize = 0;
    while (i < s.len / 2) : (i += 1) {
        if (s[i] != s[s.len - 1 - i]) return false;
    }
    return true;
}

const TestCase = struct { input: []const u8, expected: bool };

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const test_cases = [_]TestCase{
        .{ .input = "", .expected = true },        .{ .input = "a", .expected = true },
        .{ .input = "aa", .expected = true },      .{ .input = "baa", .expected = false },
        .{ .input = "baab", .expected = true },    .{ .input = "ba_ab", .expected = true },
        .{ .input = "ba_ ab", .expected = false }, .{ .input = "ba _ ab", .expected = true },
        .{ .input = "abab", .expected = false },
    };
    for (test_cases) |tc| {
        if (isPalindrome(tc.input) != tc.expected) {
            std.debug.print("isPalindrome('{s}') returned {}, expected {}\n", .{ tc.input, !tc.expected, tc.expected });
            return error.TestFailed;
        }
    }

    const x = try gpa.alloc(u8, 2 << 15);
    defer gpa.free(x);
    for (0..1 << 15) |i| @memcpy(x[2 * i .. 2 * i + 2], "ab");
    if (x.len != 65536) return error.TestFailed;
    const long_palindrome = try gpa.alloc(u8, 2 * x.len);
    defer gpa.free(long_palindrome);
    @memcpy(long_palindrome[0..x.len], x);
    for (x, 0..) |c, i| long_palindrome[long_palindrome.len - 1 - i] = c;
    if (!isPalindrome(long_palindrome)) return error.TestFailed;
    if (long_palindrome.len != 131072) return error.TestFailed;

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll("All tests passed!\n");
    try w.flush();
}
