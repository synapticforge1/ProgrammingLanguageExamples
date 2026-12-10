// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const dirs = [8][2]i32{ .{ 1, 0 }, .{ 0, 1 }, .{ 1, 1 }, .{ 1, -1 }, .{ -1, 0 }, .{ 0, -1 }, .{ -1, -1 }, .{ -1, 1 } };
const n_rows = 10;
const n_cols = 10;
const grid_size = n_rows * n_cols;
const min_words = 25;
const max_sol = 128;

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
var state: u32 = 12345;

// Next pseudo-random integer in 0..n-1.
fn rnd(n: usize) usize {
    state = state *% 1664525 +% 1013904223;
    return (state >> 8) % @as(u32, @intCast(n));
}

fn shuffle(a: [][]const u8) void {
    var i: usize = a.len - 1;
    while (i > 0) : (i -= 1) {
        const j = rnd(i + 1);
        const t = a[i];
        a[i] = a[j];
        a[j] = t;
    }
}

const Grid = struct {
    num_attempts: usize = 0,
    cells: [n_rows][n_cols]u8 = @splat(@as([n_cols]u8, @splat(' '))),
    solutions: [max_sol][40]u8 = undefined,
    sol_len: [max_sol]usize = undefined,
    nsol: usize = 0,
};

fn readWords(gpa: std.mem.Allocator, io: std.Io, filename: []const u8) !std.ArrayList([]const u8) {
    const data = try std.Io.Dir.cwd().readFileAlloc(io, filename, gpa, .unlimited);
    var words: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, data, '\n');
    while (it.next()) |raw| {
        const s = std.mem.trim(u8, raw, " \t\r");
        if (s.len < 3 or s.len > n_cols) continue;
        var ok = true;
        for (s) |ch| {
            if (ch < 'a' or ch > 'z') {
                ok = false;
                break;
            }
        }
        if (ok) try words.append(gpa, s);
    }
    return words;
}

fn placeMessage(grid: *Grid, msg: []const u8) usize {
    var clean: [64]u8 = undefined;
    var m: usize = 0;
    for (msg) |c0| {
        const ch = std.ascii.toUpper(c0);
        if (ch >= 'A' and ch <= 'Z') {
            clean[m] = ch;
            m += 1;
        }
    }
    if (m > 0 and m < grid_size) {
        const gap_size = grid_size / m;
        for (0..m) |i| {
            const pos = i * gap_size + rnd(gap_size + 1);
            grid.cells[pos / n_cols][pos % n_cols] = clean[i];
        }
        return m;
    }
    return 0;
}

fn tryLocation(grid: *Grid, word: []const u8, direction: usize, pos: usize) usize {
    const r: i32 = @intCast(pos / n_cols);
    const c: i32 = @intCast(pos % n_cols);
    const length: i32 = @intCast(word.len);
    const dc = dirs[direction][0];
    const dr = dirs[direction][1];

    // check bounds
    if ((dc == 1 and (length + c) > n_cols) or (dc == -1 and (length - 1) > c) or
        (dr == 1 and (length + r) > n_rows) or (dr == -1 and (length - 1) > r))
        return 0;

    var rr = r;
    var cc = c;
    var overlaps: usize = 0;

    // check cells
    for (word) |ch| {
        const cell = grid.cells[@intCast(rr)][@intCast(cc)];
        if (cell != ' ' and cell != ch) return 0;
        cc += dc;
        rr += dr;
    }

    rr = r;
    cc = c;
    // place
    for (word, 0..) |ch, i| {
        const cell = &grid.cells[@intCast(rr)][@intCast(cc)];
        if (cell.* == ch) {
            overlaps += 1;
        } else {
            cell.* = ch;
        }
        if (i < word.len - 1) {
            cc += dc;
            rr += dr;
        }
    }

    const placed = word.len - overlaps;
    if (placed > 0 and grid.nsol < max_sol) {
        const s = std.fmt.bufPrint(&grid.solutions[grid.nsol], "{s: <10} ({d},{d})({d},{d})", .{ word, c, r, cc, rr }) catch unreachable;
        grid.sol_len[grid.nsol] = s.len;
        grid.nsol += 1;
    }
    return placed;
}

fn tryPlaceWord(grid: *Grid, word: []const u8) usize {
    const rand_dir = rnd(dirs.len);
    const rand_pos = rnd(grid_size);
    for (0..dirs.len) |d| {
        const direction = (d + rand_dir) % dirs.len;
        for (0..grid_size) |p| {
            const pos = (p + rand_pos) % grid_size;
            const placed = tryLocation(grid, word, direction, pos);
            if (placed > 0) return placed;
        }
    }
    return 0;
}

fn createWordSearch(grid: *Grid, words: [][]const u8) void {
    var num_attempts: usize = 0;
    while (num_attempts < 100) {
        num_attempts += 1;
        shuffle(words);
        grid.* = .{};
        const message_len = placeMessage(grid, "Rosetta Code");
        const target = grid_size - message_len;
        var cells_filled: usize = 0;
        for (words) |word| {
            cells_filled += tryPlaceWord(grid, word);
            if (cells_filled == target) {
                if (grid.nsol >= min_words) {
                    grid.num_attempts = num_attempts;
                    return;
                }
                break; // grid is full but we didn't pack enough words, start over
            }
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const words = try readWords(init.gpa, init.io, "rsc/unixdict.txt");
    const grid = try init.gpa.create(Grid);
    grid.* = .{};
    createWordSearch(grid, words.items);

    if (grid.num_attempts == 0) {
        try w.print("No grid to display\n", .{});
    } else {
        const size = grid.nsol;
        try w.print("Attempts: {d}\n", .{grid.num_attempts});
        try w.print("Number of words: {d}\n", .{size});
        try w.print("\n     0  1  2  3  4  5  6  7  8  9\n\n", .{});
        for (0..n_rows) |r| {
            try w.print("{d}   ", .{r});
            for (0..n_cols) |c| try w.print(" {c} ", .{grid.cells[r][c]});
            try w.print("\n", .{});
        }
        try w.print("\n", .{});
        var i: usize = 0;
        while (i + 1 < size) : (i += 2) {
            try w.print("{s}   {s}\n", .{ grid.solutions[i][0..grid.sol_len[i]], grid.solutions[i + 1][0..grid.sol_len[i + 1]] });
        }
        if (size % 2 == 1) try w.print("{s}\n", .{grid.solutions[size - 1][0..grid.sol_len[size - 1]]});
    }
    try w.flush();
}
