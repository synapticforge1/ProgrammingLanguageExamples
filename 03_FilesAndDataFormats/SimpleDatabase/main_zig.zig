// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_zig/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
const std = @import("std");

const work = "work_zig";
const db = "work_zig/simdb.csv";

const Row = []const []const u8;

const Args = struct {
    command: []const u8 = "pa",
    desc: []const u8 = "",
    tag: []const u8 = "",
    date: []const u8 = "",
    fields: std.ArrayList([2][]const u8) = .empty,
    interactive: bool = false,
};

var io: std.Io = undefined;
var gpa: std.mem.Allocator = undefined;
var w: *std.Io.Writer = undefined;
const cwd = std.Io.Dir.cwd;

fn out(comptime fmt: []const u8, args: anytype) void {
    w.print(fmt, args) catch {};
}

// ---- CSV (quotes, doubled quotes, commas) ----
fn parseCsv(s: []const u8) !std.ArrayList(Row) {
    var rows: std.ArrayList(Row) = .empty;
    var row: std.ArrayList([]const u8) = .empty;
    var f: std.ArrayList(u8) = .empty;
    var inq = false;
    var any = false;
    var i: usize = 0;
    while (i < s.len) : (i += 1) {
        const c = s[i];
        if (inq) {
            if (c == '"') {
                if (i + 1 < s.len and s[i + 1] == '"') {
                    try f.append(gpa, '"');
                    i += 1;
                } else inq = false;
            } else try f.append(gpa, c);
        } else if (c == '"') {
            inq = true;
            any = true;
        } else if (c == ',') {
            try row.append(gpa, try f.toOwnedSlice(gpa));
            any = true;
        } else if (c == '\n' or c == '\r') {
            if (c == '\r' and i + 1 < s.len and s[i + 1] == '\n') i += 1;
            if (any or f.items.len > 0) {
                try row.append(gpa, try f.toOwnedSlice(gpa));
                try rows.append(gpa, try row.toOwnedSlice(gpa));
            }
            row = .empty;
            f.clearRetainingCapacity();
            any = false;
        } else {
            try f.append(gpa, c);
            any = true;
        }
    }
    if (any or f.items.len > 0) {
        try row.append(gpa, try f.toOwnedSlice(gpa));
        try rows.append(gpa, try row.toOwnedSlice(gpa));
    }
    return rows;
}

fn csvLine(buf: *std.ArrayList(u8), row: Row) !void {
    for (row, 0..) |f, i| {
        if (i > 0) try buf.append(gpa, ',');
        if (std.mem.indexOfAny(u8, f, ",\"\r\n") != null) {
            try buf.append(gpa, '"');
            for (f) |c| {
                if (c == '"') try buf.append(gpa, '"');
                try buf.append(gpa, c);
            }
            try buf.append(gpa, '"');
        } else try buf.appendSlice(gpa, f);
    }
    try buf.append(gpa, '\n');
}

fn exists() bool {
    cwd().access(io, db, .{}) catch return false;
    return true;
}

fn readText() ![]u8 {
    return cwd().readFileAlloc(io, db, gpa, .unlimited);
}

fn readRows() !std.ArrayList(Row) {
    return parseCsv(try readText());
}

fn fld(r: Row, i: usize) []const u8 {
    return if (i < r.len) r[i] else "";
}

fn printRecord(r: Row) void {
    out("\nDate: {s}\nTag: {s}\nDesc: {s}\nFields: {s}\n", .{ fld(r, 3), fld(r, 1), fld(r, 0), fld(r, 2) });
}

// ---- commands ----
fn doAdd(a: *Args) !void {
    // a Python dict: a repeated key keeps its first place and takes the last value
    var keys: std.ArrayList([]const u8) = .empty;
    var vals: std.ArrayList([]const u8) = .empty;
    for (a.fields.items) |kv| {
        var found = false;
        for (keys.items, 0..) |k, j| {
            if (std.mem.eql(u8, k, kv[0])) {
                vals.items[j] = kv[1];
                found = true;
            }
        }
        if (!found) {
            try keys.append(gpa, kv[0]);
            try vals.append(gpa, kv[1]);
        }
    }
    var fields: std.ArrayList(u8) = .empty;
    try fields.append(gpa, '{');
    for (keys.items, 0..) |k, j| {
        if (j > 0) try fields.appendSlice(gpa, ", ");
        try fields.print(gpa, "'{s}': '{s}'", .{ k, vals.items[j] });
    }
    try fields.append(gpa, '}');
    var text: std.ArrayList(u8) = .empty;
    try text.appendSlice(gpa, try readText());
    const rec = [_][]const u8{ a.desc, a.tag, fields.items, a.date };
    try csvLine(&text, &rec);
    try cwd().writeFile(io, .{ .sub_path = db, .data = text.items });
    out("Added record to simdb.csv\n", .{});
}

fn doRemove(a: *Args) !void {
    if (a.desc.len == 0) return out("Error: -d (description) is required to identify the record to remove.\n", .{});
    if (!exists()) return out("Database not found.\n", .{});
    var text: std.ArrayList(u8) = .empty;
    for ((try readRows()).items) |r| {
        if (!std.mem.eql(u8, r[0], a.desc)) try csvLine(&text, r);
    }
    try cwd().writeFile(io, .{ .sub_path = db, .data = text.items });
    out("Removed records matching \"{s}\"\n", .{a.desc});
}

fn doPl() !void {
    if (!exists()) return out("Database empty or not found.\n", .{});
    const rows = try readRows();
    if (rows.items.len > 0) printRecord(rows.items[rows.items.len - 1]) else out("No records found.\n", .{});
}

fn doPt(a: *Args) !void {
    if (a.tag.len == 0) return out("Error: -t (tag) is required for this command.\n", .{});
    if (!exists()) return out("Database not found.\n", .{});
    for ((try readRows()).items) |r| {
        if (r.len > 1 and std.mem.eql(u8, r[1], a.tag)) printRecord(r);
    }
}

fn dateLess(_: void, x: Row, y: Row) bool {
    return std.mem.order(u8, x[3], y[3]) == .lt;
}

fn doPa() !void {
    if (!exists()) return out("Database not found.\n", .{});
    var recs: std.ArrayList(Row) = .empty;
    for ((try readRows()).items) |r| {
        if (r.len >= 4) try recs.append(gpa, r);
    }
    if (recs.items.len == 0) return out("No records to display.\n", .{});
    std.mem.sort(Row, recs.items, {}, dateLess); // std.mem.sort is stable
    for (recs.items) |r| printRecord(r);
}

// returns false when the session should end
fn runLogic(a: *Args) !bool {
    const c = a.command;
    if (std.mem.eql(u8, c, "exit")) {
        out("Exiting...\n", .{});
        return false;
    } else if (std.mem.eql(u8, c, "add")) {
        if (a.date.len == 0) {
            const ts = std.Io.Timestamp.now(io, .real);
            const secs: u64 = @intCast(ts.toSeconds());
            const es = std.time.epoch.EpochSeconds{ .secs = secs };
            const yd = es.getEpochDay().calculateYearDay();
            const md = yd.calculateMonthDay();
            const ds = es.getDaySeconds();
            a.date = try std.fmt.allocPrint(gpa, "{d:0>4}-{d:0>2}-{d:0>2}T{d:0>2}:{d:0>2}:{d:0>2}.000000+00:00", .{
                yd.year, md.month.numeric(), md.day_index + 1, ds.getHoursIntoDay(), ds.getMinutesIntoHour(), ds.getSecondsIntoMinute(),
            });
        }
        try doAdd(a);
    } else if (std.mem.eql(u8, c, "remove")) try doRemove(a) else if (std.mem.eql(u8, c, "pl")) try doPl() else if (std.mem.eql(u8, c, "pt")) try doPt(a) else if (std.mem.eql(u8, c, "pa")) try doPa();
    return true;
}

fn isCommand(s: []const u8) bool {
    const names = [_][]const u8{ "add", "remove", "pl", "pt", "pa", "exit" };
    for (names) |n| if (std.mem.eql(u8, s, n)) return true;
    return false;
}

fn parseArgs(t: []const []const u8) !?Args {
    var a = Args{};
    var have = false;
    var i: usize = 0;
    while (i < t.len) : (i += 1) {
        const s = t[i];
        if (std.mem.eql(u8, s, "-d") or std.mem.eql(u8, s, "--description")) {
            if (i + 1 >= t.len) return null;
            i += 1;
            a.desc = t[i];
        } else if (std.mem.eql(u8, s, "-t") or std.mem.eql(u8, s, "--tag")) {
            if (i + 1 >= t.len) return null;
            i += 1;
            a.tag = t[i];
        } else if (std.mem.eql(u8, s, "-D") or std.mem.eql(u8, s, "--date")) {
            if (i + 1 >= t.len) return null;
            i += 1;
            a.date = t[i];
        } else if (std.mem.eql(u8, s, "-f") or std.mem.eql(u8, s, "--field")) {
            if (i + 2 >= t.len) return null;
            try a.fields.append(gpa, .{ t[i + 1], t[i + 2] });
            i += 2;
        } else if (std.mem.eql(u8, s, "-i") or std.mem.eql(u8, s, "--interactive")) {
            a.interactive = true;
        } else if (isCommand(s)) {
            if (have) return null;
            a.command = s;
            have = true;
        } else return null;
    }
    return a;
}

// shlex.split: whitespace, 'single' and "double" quotes
fn shlex(s: []const u8) !std.ArrayList([]const u8) {
    var res: std.ArrayList([]const u8) = .empty;
    var cur: std.ArrayList(u8) = .empty;
    var in_tok = false;
    var q: u8 = 0;
    for (s) |c| {
        if (q != 0) {
            if (c == q) q = 0 else try cur.append(gpa, c);
        } else if (c == '\'' or c == '"') {
            q = c;
            in_tok = true;
        } else if (c == ' ' or c == '\t') {
            if (in_tok) {
                try res.append(gpa, try cur.toOwnedSlice(gpa));
                in_tok = false;
            }
        } else {
            try cur.append(gpa, c);
            in_tok = true;
        }
    }
    if (in_tok) try res.append(gpa, try cur.toOwnedSlice(gpa));
    return res;
}

fn startInteractive() !void {
    out("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n", .{});
    var rbuf: [4096]u8 = undefined;
    var fr: std.Io.File.Reader = .init(.stdin(), io, &rbuf);
    const r = &fr.interface;
    while (true) {
        out("\nsimdb> ", .{});
        try w.flush();
        const l = (try r.takeDelimiter('\n')) orelse break;
        const line = std.mem.trim(u8, l, " \t\r\n");
        if (line.len == 0) continue;
        const toks = try shlex(line);
        var a = (try parseArgs(toks.items)) orelse {
            std.debug.print("simdb: invalid arguments\n", .{});
            continue;
        };
        if (!try runLogic(&a)) break;
    }
}

// Windows can briefly hold a deleted file, so removal retries.
fn removeWork() void {
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd().deleteTree(io, work) catch {};
        cwd().access(io, work, .{}) catch |e| if (e == error.FileNotFound) return;
        io.sleep(.fromMilliseconds(20), .awake) catch {};
    }
    cwd().deleteTree(io, work) catch @panic("cannot remove work_zig");
}

pub fn main(init: std.process.Init) !void {
    io = init.io;
    gpa = init.arena.allocator();
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    w = &fw.interface;

    removeWork();
    try cwd().createDirPath(io, work);
    const data = try cwd().readFileAlloc(io, "rsc/simdb.csv", gpa, .unlimited);
    try cwd().writeFile(io, .{ .sub_path = db, .data = data });

    const argv = try init.minimal.args.toSlice(gpa);
    if (try parseArgs(argv[1..])) |parsed| {
        var a = parsed;
        if (a.interactive) try startInteractive() else _ = try runLogic(&a);
    }
    try w.flush();
    removeWork();
}
