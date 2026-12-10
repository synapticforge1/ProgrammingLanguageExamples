// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scripted_input instead of the keyboard, and the start word is fixed.
const start_word = "boat";
const scripted_input = [_][]const u8{ "alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty" };

const Game = struct {
    w: *std.Io.Writer,
    pos: usize = 0,

    // Stand-in for reading a line: print the prompt and the next scripted line.
    fn readLine(self: *Game, prompt: []const u8) ![]const u8 {
        const line = scripted_input[self.pos];
        self.pos += 1;
        try self.w.print("{s}{s}\n", .{ prompt, line });
        return line;
    }
};

const Dict = std.StringHashMapUnmanaged(void);

fn contains(list: []const []const u8, w: []const u8) bool {
    for (list) |x| if (std.mem.eql(u8, x, w)) return true;
    return false;
}

fn removeAt(buf: []u8, s: []const u8, i: usize) []const u8 {
    @memcpy(buf[0..i], s[0..i]);
    @memcpy(buf[i .. s.len - 1], s[i + 1 ..]);
    return buf[0 .. s.len - 1];
}

fn isWordiff(w: *std.Io.Writer, wordiffs: []const []const u8, word: []const u8, dic: *const Dict, comment: bool) !bool {
    if (!dic.contains(word)) {
        if (comment) try w.print("That word is not in my dictionary\n", .{});
        return false;
    }
    if (contains(wordiffs, word)) {
        if (comment) try w.print("That word was already used.\n", .{});
        return false;
    }
    const prev = wordiffs[wordiffs.len - 1];
    var buf: [256]u8 = undefined;
    if (word.len < prev.len) {
        var ans = false;
        for (0..prev.len) |i| {
            if (std.mem.eql(u8, removeAt(&buf, prev, i), word)) {
                ans = true;
                break;
            }
        }
        if (!ans and comment) try w.print("Word is not derived by removal of one letter.\n", .{});
        return ans;
    } else if (word.len > prev.len) {
        var diff: [26]i32 = @splat(0);
        for (word) |c| diff[c - 'a'] += 1;
        for (prev) |c| diff[c - 'a'] -= 1;
        var extra: i32 = 0;
        for (diff) |d| if (d > 0) {
            extra += d;
        };
        if (extra != 1) {
            if (comment) try w.print("More than one character insertion difference.\n", .{});
            return false;
        }
        var ans = false;
        for (0..word.len) |i| {
            if (std.mem.eql(u8, removeAt(&buf, word, i), prev)) {
                ans = true;
                break;
            }
        }
        if (!ans and comment) try w.print("Word is not derived by insertion of one letter.\n", .{});
        return ans;
    }
    var diffcount: usize = 0;
    for (word, prev) |a, b| if (a != b) {
        diffcount += 1;
    };
    if (diffcount != 1) {
        if (comment) try w.print("More or less than exactly one character changed.\n", .{});
        return false;
    }
    return true;
}

fn lessThan(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.lessThan(u8, a, b);
}

pub fn main(init: std.process.Init) !void {
    var obuf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;
    defer w.flush() catch {};
    const gpa = init.gpa;
    var game = Game{ .w = w };

    try w.print("--- WELCOME TO WORDIFF ---\n", .{});
    try w.print("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.\n", .{});
    try w.print("Example: CAT -> COAT -> BOAT -> BOT\n", .{});
    try w.print("--------------------------\n", .{});

    try w.print("Initializing dictionary...\n", .{});
    var arena_state = std.heap.ArenaAllocator.init(gpa);
    const arena = arena_state.allocator();
    var dic: Dict = .empty;
    var words: std.ArrayList([]const u8) = .empty; // every distinct word, in file order
    const data = std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/words.txt", arena, .limited(64 * 1024 * 1024)) catch {
        try w.print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.\n", .{});
        return;
    };
    var lines = std.mem.splitScalar(u8, data, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len < 3) continue;
        var ok = true;
        const lower = try arena.alloc(u8, line.len);
        for (line, 0..) |c, i| {
            lower[i] = std.ascii.toLower(c);
            if (lower[i] < 'a' or lower[i] > 'z') ok = false;
        }
        if (!ok) continue;
        const gop = try dic.getOrPut(arena, lower);
        if (!gop.found_existing) try words.append(arena, lower);
    }
    if (words.items.len == 0) {
        try w.print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.\n", .{});
        return;
    }

    // The start word must be three or four letters long
    if (!dic.contains(start_word) or (start_word.len != 3 and start_word.len != 4)) @panic("bad start word");
    var wordiffs: std.ArrayList([]const u8) = .empty;
    try wordiffs.append(arena, start_word);

    // players
    const names = std.mem.trim(u8, try game.readLine("Space separated list of contestants (leave empty for single player): "), " \t");
    var players: std.ArrayList([]const u8) = .empty;
    var it = std.mem.tokenizeAny(u8, names, " \t");
    while (it.next()) |n| {
        const p = try arena.alloc(u8, n.len);
        for (n, 0..) |c, i| p[i] = if (i == 0) std.ascii.toUpper(c) else std.ascii.toLower(c);
        try players.append(arena, p);
    }
    if (players.items.len == 0) try players.append(arena, "User");
    try w.print("\nStarting word: {s}\n", .{start_word});

    var turn: usize = 0;
    while (true) : (turn += 1) {
        const name = players.items[turn % players.items.len];
        const prompt = try std.fmt.allocPrint(arena, "{s} ({s}): ", .{ name, wordiffs.items[wordiffs.items.len - 1] });
        const typed = std.mem.trim(u8, try game.readLine(prompt), " \t");
        const word = try arena.alloc(u8, typed.len);
        for (typed, 0..) |c, i| word[i] = std.ascii.toLower(c);
        if (try isWordiff(w, wordiffs.items, word, &dic, true)) {
            try wordiffs.append(arena, word);
        } else {
            try w.print("\nGAME OVER {s}!\n", .{name});
            // valid alternative words, in alphabetical order, at most ten of them
            var found: std.ArrayList([]const u8) = .empty;
            for (words.items) |cand| {
                if (!contains(wordiffs.items, cand) and try isWordiff(w, wordiffs.items, cand, &dic, false))
                    try found.append(arena, cand);
            }
            std.mem.sort([]const u8, found.items, {}, lessThan);
            if (found.items.len > 0) {
                try w.print("You could have used: ", .{});
                for (found.items[0..@min(found.items.len, 10)], 0..) |s, i| {
                    if (i > 0) try w.print(", ", .{});
                    try w.print("{s}", .{s});
                }
                try w.print("\n", .{});
            }
            break;
        }
    }
}
