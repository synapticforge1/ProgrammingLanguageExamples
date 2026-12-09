// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (new ArrayList/Io APIs) and the shared test data. See ATTRIBUTION.md.
const std = @import("std");
const mem = std.mem;
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;

// Only covers ISO-8859-1 accented characters plus, for consistency, Ÿ
const UC_ACCENTS = [_][]const u8{ "ÀÁÂÃÄÅ", "Ç", "ÈÉÊË", "ÌÍÎÏ", "Ñ", "ÒÓÔÕÖØ", "ÙÚÛÜ", "ÝŸ" };
const LC_ACCENTS = [_][]const u8{ "àáâãäå", "ç", "èéêë", "ìíîï", "ñ", "òóôõöø", "ùúûü", "ýÿ" };
const UC_UNACCENTS = [_][]const u8{ "A", "C", "E", "I", "N", "O", "U", "Y" };
const LC_UNACCENTS = [_][]const u8{ "a", "c", "e", "i", "n", "o", "u", "y" };

// Only the more common ligatures
const UC_LIGATURES = [_][]const u8{ "Æ", "Ĳ", "Œ" };
const LC_LIGATURES = [_][]const u8{ "æ", "ĳ", "œ" };
const UC_SEPARATES = [_][]const u8{ "AE", "IJ", "OE" };
const LC_SEPARATES = [_][]const u8{ "ae", "ij", "oe" };

// Miscellaneous replacements
const MISC_LETTERS = [_][]const u8{ "ß", "ſ", "ʒ" };
const MISC_REPLACEMENTS = [_][]const u8{ "ss", "s", "s" };

// Remove leading spaces
fn leftTrim(allocator: Allocator, text: []const u8) ![]u8 {
    var i: usize = 0;
    while (i < text.len and text[i] == ' ') : (i += 1) {}
    return allocator.dupe(u8, text[i..]);
}

// Replace multiple spaces with a single space
fn replaceSpaces(allocator: Allocator, text: []const u8) ![]u8 {
    var result: ArrayList(u8) = .empty;

    var i: usize = 0;
    var inSpaces = false;
    while (i < text.len) : (i += 1) {
        if (text[i] == ' ') {
            if (!inSpaces) {
                try result.append(allocator, ' ');
                inSpaces = true;
            }
        } else {
            try result.append(allocator, text[i]);
            inSpaces = false;
        }
    }

    return result.toOwnedSlice(allocator);
}

// Replace whitespace with a single space
fn replaceWhitespace(allocator: Allocator, text: []const u8) ![]u8 {
    var result: ArrayList(u8) = .empty;

    var i: usize = 0;
    var inWhitespace = false;
    while (i < text.len) : (i += 1) {
        if (std.ascii.isWhitespace(text[i])) {
            if (!inWhitespace) {
                try result.append(allocator, ' ');
                inWhitespace = true;
            }
        } else {
            try result.append(allocator, text[i]);
            inWhitespace = false;
        }
    }

    return result.toOwnedSlice(allocator);
}

// Display strings including whitespace as if the latter were literal characters
fn toDisplayString(allocator: Allocator, text: []const u8) ![]u8 {
    const whitespace_1 = [_][]const u8{ "\t", "\n", "\x0B", "\x0C", "\r" };
    const whitespace_2 = [_][]const u8{ "\\t", "\\n", "\\u000b", "\\u000c", "\\r" };

    var result: ArrayList(u8) = .empty;

    var i: usize = 0;
    while (i < text.len) : (i += 1) {
        var replaced = false;
        for (whitespace_1, 0..) |ws, j| {
            if (i + ws.len <= text.len and mem.eql(u8, text[i .. i + ws.len], ws)) {
                try result.appendSlice(allocator, whitespace_2[j]);
                i += ws.len - 1;
                replaced = true;
                break;
            }
        }

        if (!replaced) {
            try result.append(allocator, text[i]);
        }
    }

    return result.toOwnedSlice(allocator);
}

// Transform the string into lower case
fn toLowerCase(allocator: Allocator, text: []const u8) ![]u8 {
    var result = try allocator.alloc(u8, text.len);
    errdefer allocator.free(result);

    for (text, 0..) |c, i| {
        result[i] = std.ascii.toLower(c);
    }

    return result;
}

// Pad each numeric character with leading zeros to a total length of 20
fn zeroPadding(allocator: Allocator, text: []const u8) ![]u8 {
    var result: ArrayList(u8) = .empty;

    var i: usize = 0;
    while (i < text.len) {
        if (std.ascii.isDigit(text[i]) or (text[i] == '-' and i + 1 < text.len and std.ascii.isDigit(text[i + 1]))) {
            const start = i;
            if (text[i] == '-') {
                i += 1;
            }
            while (i < text.len and std.ascii.isDigit(text[i])) : (i += 1) {}

            const numStr = text[start..i];
            const padding = if (numStr.len < 20) 20 - numStr.len else 0;

            for (0..padding) |_| {
                try result.append(allocator, '0');
            }
            try result.appendSlice(allocator, numStr);
        } else {
            try result.append(allocator, text[i]);
            i += 1;
        }
    }

    return result.toOwnedSlice(allocator);
}

fn removeTitle(allocator: Allocator, text: []const u8) ![]u8 {
    if (text.len >= 4 and mem.eql(u8, text[0..4], "The ")) {
        return allocator.dupe(u8, text[4..]);
    } else if (text.len >= 3 and mem.eql(u8, text[0..3], "An ")) {
        return allocator.dupe(u8, text[3..]);
    } else if (text.len >= 2 and mem.eql(u8, text[0..2], "A ")) {
        return allocator.dupe(u8, text[2..]);
    } else {
        return allocator.dupe(u8, text);
    }
}

// Replace accented letters with their unaccented equivalent
fn replaceAccents(allocator: Allocator, text: []const u8) ![]u8 {
    var result: ArrayList(u8) = .empty;

    var i: usize = 0;
    while (i < text.len) {
        // Handle UTF-8 characters
        var char: [4]u8 = undefined;
        var char_len: usize = 0;

        if ((text[i] & 0x80) == 0) {
            // ASCII character
            try result.append(allocator, text[i]);
            i += 1;
            continue;
        }

        // Extract UTF-8 character
        if ((text[i] & 0xE0) == 0xC0) {
            char_len = 2;
        } else if ((text[i] & 0xF0) == 0xE0) {
            char_len = 3;
        } else if ((text[i] & 0xF8) == 0xF0) {
            char_len = 4;
        } else {
            // Invalid UTF-8, just copy
            try result.append(allocator, text[i]);
            i += 1;
            continue;
        }

        if (i + char_len > text.len) {
            // Incomplete UTF-8 sequence
            try result.append(allocator, text[i]);
            i += 1;
            continue;
        }

        @memcpy(char[0..char_len], text[i .. i + char_len]);

        var replaced = false;
        const charSlice = char[0..char_len];

        for (UC_ACCENTS, 0..) |accents, j| {
            if (containsUtf8Char(accents, charSlice)) {
                try result.appendSlice(allocator, UC_UNACCENTS[j]);
                replaced = true;
                break;
            }
        }

        if (!replaced) {
            for (LC_ACCENTS, 0..) |accents, j| {
                if (containsUtf8Char(accents, charSlice)) {
                    try result.appendSlice(allocator, LC_UNACCENTS[j]);
                    replaced = true;
                    break;
                }
            }
        }

        if (!replaced) {
            try result.appendSlice(allocator, charSlice);
        }

        i += char_len;
    }

    return result.toOwnedSlice(allocator);
}

// Accent replacement followed by case folding, as used by the shared test data
fn replaceAccentsNoCase(allocator: Allocator, text: []const u8) ![]u8 {
    return toLowerCase(allocator, try replaceAccents(allocator, text));
}

// Helper function to check if a UTF-8 string contains a character
fn containsUtf8Char(haystack: []const u8, needle: []const u8) bool {
    var i: usize = 0;
    while (i < haystack.len) {
        const char_len = utf8CharLen(haystack[i]);
        if (i + char_len <= haystack.len and mem.eql(u8, haystack[i .. i + char_len], needle)) {
            return true;
        }
        i += char_len;
    }
    return false;
}

// Helper function to get UTF-8 character length
fn utf8CharLen(first_byte: u8) usize {
    if ((first_byte & 0x80) == 0) return 1;
    if ((first_byte & 0xE0) == 0xC0) return 2;
    if ((first_byte & 0xF0) == 0xE0) return 3;
    if ((first_byte & 0xF8) == 0xF0) return 4;
    return 1; // invalid UTF-8, treat as single byte
}

// Replace each letter of `letters` with the matching entry of `replacements`
fn replaceLetters(allocator: Allocator, text: []const u8, letters: []const []const u8, replacements: []const []const u8) ![]u8 {
    var result: ArrayList(u8) = .empty;
    try result.appendSlice(allocator, text);

    for (letters, 0..) |letter, i| {
        var newResult: ArrayList(u8) = .empty;

        var j: usize = 0;
        while (j < result.items.len) {
            const char_len = utf8CharLen(result.items[j]);
            if (j + char_len <= result.items.len and isUtf8Char(result.items[j .. j + char_len], letter)) {
                try newResult.appendSlice(allocator, replacements[i]);
                j += char_len;
            } else {
                try newResult.append(allocator, result.items[j]);
                j += 1;
            }
        }

        result = newResult;
    }

    return result.toOwnedSlice(allocator);
}

// Replace ligatures with separated letters
fn replaceLigatures(allocator: Allocator, text: []const u8) ![]u8 {
    const upper = try replaceLetters(allocator, text, &UC_LIGATURES, &UC_SEPARATES);
    return replaceLetters(allocator, upper, &LC_LIGATURES, &LC_SEPARATES);
}

// Helper function to compare UTF-8 characters
fn isUtf8Char(a: []const u8, b: []const u8) bool {
    return mem.eql(u8, a, b);
}

// Replace miscellaneous letters with their equivalent replacements
fn replaceCharacters(allocator: Allocator, text: []const u8) ![]u8 {
    return replaceLetters(allocator, text, &MISC_LETTERS, &MISC_REPLACEMENTS);
}

// Custom context for sort comparators
const Transform = *const fn (Allocator, []const u8) anyerror![]u8;

const SortContext = struct {
    allocator: Allocator,
    transform: Transform,
};

fn lessThan(ctx: SortContext, lhs: []const u8, rhs: []const u8) bool {
    const l = ctx.transform(ctx.allocator, lhs) catch return false;
    const r = ctx.transform(ctx.allocator, rhs) catch return false;
    return mem.lessThan(u8, l, r);
}

// Sort `items` by the transformed text, then print each (quoted, optionally with whitespace shown)
fn sortAndPrint(allocator: Allocator, w: anytype, items: []const []const u8, transform: Transform, display: bool) !void {
    const sorted = try allocator.dupe([]const u8, items);
    std.sort.insertion([]const u8, sorted, SortContext{ .allocator = allocator, .transform = transform }, lessThan);
    for (sorted) |s| {
        try w.writeAll("'");
        if (display) {
            try w.writeAll(try toDisplayString(allocator, s));
        } else {
            try w.writeAll(s);
        }
        try w.writeAll("'\n");
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const stdout = &fw.interface;
    const allocator = init.arena.allocator();

    try stdout.print("The 9 string lists, sorted 'naturally':\n", .{});

    const s1 = [_][]const u8{
        "ignore leading spaces: 2-2",
        " ignore leading spaces: 2-1",
        "  ignore leading spaces: 2+0",
        "   ignore leading spaces: 2+1",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s1, leftTrim, false);

    const s2 = [_][]const u8{
        "ignore m.a.s spaces: 2-2",
        "ignore m.a.s  spaces: 2-1",
        "ignore m.a.s   spaces: 2+0",
        "ignore m.a.s    spaces: 2+1",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s2, replaceSpaces, false);

    const s3 = [_][]const u8{
        "Equiv. spaces: 3-3",
        "Equiv.\rspaces: 3-2",
        "Equiv.\x0Cspaces: 3-1",
        "Equiv.\x0Bspaces: 3+0",
        "Equiv.\nspaces: 3+1",
        "Equiv.\tspaces: 3+2",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s3, replaceWhitespace, true);

    const s4 = [_][]const u8{
        "cASE INDEPENENT: 3-2",
        "caSE INDEPENENT: 3-1",
        "casE INDEPENENT: 3+0",
        "case INDEPENENT: 3+1",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s4, toLowerCase, false);

    const s5 = [_][]const u8{
        "foo100bar99baz0.txt",
        "foo100bar10baz0.txt",
        "foo1000bar99baz10.txt",
        "foo1000bar99baz9.txt",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s5, zeroPadding, false);

    const s6 = [_][]const u8{
        "The Wind in the Willows",
        "The 40th step more",
        "The 39 steps",
        "Wanda",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s6, removeTitle, false);

    const s7 = [_][]const u8{
        "Equiv. ý accents: 2-2",
        "Equiv. Ý accents: 2-1",
        "Equiv. y accents: 2+0",
        "Equiv. Y accents: 2+1",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s7, replaceAccentsNoCase, false);

    const s8 = [_][]const u8{
        "Ĳ ligatured ij",
        "no ligature",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s8, replaceLigatures, false);

    const s9 = [_][]const u8{
        "Start with an ʒ: 2-2",
        "Start with an ſ: 2-1",
        "Start with an ß: 2+0",
        "Start with an s: 2+1",
    };
    try stdout.print("\n", .{});
    try sortAndPrint(allocator, stdout, &s9, replaceCharacters, false);

    try stdout.flush();
}
