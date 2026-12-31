// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
const std = @import("std");

const MAX_INCLUDE_DEPTH = 5;

const Macro = struct { params: []const []const u8, expr: []const u8 };

const State = struct {
    gpa: std.mem.Allocator,
    io: std.Io,
    constants: std.StringHashMap([]const u8),
    macros: std.StringHashMap(Macro),
    out: std.ArrayList(u8),
};

fn isWord(c: u8) bool {
    return std.ascii.isAlphanumeric(c) or c == '_';
}
fn isIdentStart(c: u8) bool {
    return std.ascii.isAlphabetic(c) or c == '_';
}
fn isParamChar(c: u8) bool {
    return isWord(c) or c == '.' or c == ',' or c == ' ' or c == '\t';
}

fn fail(message: []const u8) noreturn {
    std.debug.print("{s}\n", .{message});
    std.process.exit(1);
}

// #include "file" -> file name, or null
fn matchInclude(line: []const u8) ?[]const u8 {
    if (!std.mem.startsWith(u8, line, "#include")) return null;
    var i: usize = 8;
    if (i >= line.len or (line[i] != ' ' and line[i] != '\t')) return null;
    while (i < line.len and (line[i] == ' ' or line[i] == '\t')) i += 1;
    if (i >= line.len or line[i] != '"') return null;
    i += 1;
    const b = i;
    if (i >= line.len or !isIdentStart(line[i])) return null;
    while (i < line.len and (isWord(line[i]) or line[i] == '.' or line[i] == '/')) i += 1;
    if (i >= line.len or line[i] != '"') return null;
    const name = line[b..i];
    i += 1;
    while (i < line.len and (line[i] == ' ' or line[i] == '\t')) i += 1;
    return if (i == line.len) name else null;
}

const Define = struct { name: []const u8, params: ?[]const u8, expr: []const u8 };

// #define NAME EXPR or #define NAME(PARAMS) EXPR
fn matchDefine(line: []const u8) ?Define {
    if (!std.mem.startsWith(u8, line, "#define")) return null;
    var i: usize = 7;
    const n = line.len;
    if (i >= n or (line[i] != ' ' and line[i] != '\t')) return null;
    while (i < n and (line[i] == ' ' or line[i] == '\t')) i += 1;
    if (i >= n or !isIdentStart(line[i])) return null;
    const b = i;
    while (i < n and isWord(line[i])) i += 1;
    const name = line[b..i];
    var params: ?[]const u8 = null;
    if (i < n and line[i] == '(') {
        i += 1;
        const pb = i;
        while (i < n and isParamChar(line[i])) i += 1;
        if (i >= n or line[i] != ')') return null;
        params = line[pb..i];
        i += 1;
    }
    if (i >= n or line[i] != ' ') return null;
    while (i < n and line[i] == ' ') i += 1;
    return Define{ .name = name, .params = params, .expr = line[i..] };
}

fn parseParameters(st: *State, params: []const u8) ![]const []const u8 {
    var list: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, params, ',');
    while (it.next()) |p| try list.append(st.gpa, std.mem.trim(u8, p, " \t"));
    return list.items;
}

// Appends text with each whole word replaced by the macro's argument (params given) or the constant of that name.
fn mapWords(st: *State, text: []const u8, params: ?[]const []const u8, args: []const []const u8, res: *std.ArrayList(u8)) !void {
    var i: usize = 0;
    while (i < text.len) {
        if (isWord(text[i])) {
            var j = i;
            while (j < text.len and isWord(text[j])) j += 1;
            const w = text[i..j];
            var rep: []const u8 = w;
            if (params) |ps| {
                var k = ps.len;
                while (k > 0) {
                    k -= 1;
                    if (std.mem.eql(u8, ps[k], w)) {
                        rep = args[k];
                        break;
                    }
                }
            } else if (st.constants.get(w)) |c| {
                rep = c;
            }
            try res.appendSlice(st.gpa, rep);
            i = j;
        } else {
            try res.append(st.gpa, text[i]);
            i += 1;
        }
    }
}

fn expandCall(st: *State, name: []const u8, param_text: []const u8, original: []const u8) ![]const u8 {
    const args = try parseParameters(st, param_text);
    const m = st.macros.get(name) orelse return original;
    if (args.len != m.params.len) return original;
    var body: std.ArrayList(u8) = .empty;
    try mapWords(st, m.expr, m.params, args, &body);
    var res: std.ArrayList(u8) = .empty;
    try mapWords(st, body.items, null, &.{}, &res);
    return res.items;
}

fn expandLiteral(st: *State, text: []const u8) !void {
    const n = text.len;
    var i: usize = 0;
    while (i < n) {
        if (text[i] == '#') {
            var j = i + 1;
            if (j < n and isIdentStart(text[j])) {
                while (j < n and isWord(text[j])) j += 1;
                const name = text[i + 1 .. j];
                if (j < n and text[j] == '(') {
                    j += 1;
                    const b = j;
                    while (j < n and isParamChar(text[j])) j += 1;
                    if (j + 1 < n and text[j] == ')' and text[j + 1] == '#') {
                        try st.out.appendSlice(st.gpa, try expandCall(st, name, text[b..j], text[i .. j + 2]));
                        i = j + 2;
                        continue;
                    }
                }
            }
            try st.out.append(st.gpa, '#');
            i += 1;
        } else {
            try st.out.append(st.gpa, text[i]);
            i += 1;
        }
    }
}

fn preprocess(st: *State, source: []const u8, depth: u32) !void {
    const ends_with_newline = source.len > 0 and source[source.len - 1] == '\n';
    var lines: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, source, '\n');
    while (it.next()) |l| try lines.append(st.gpa, l);
    if (lines.items[lines.items.len - 1].len == 0) _ = lines.pop();
    for (lines.items, 0..) |line, n| {
        if (matchInclude(line)) |inc| {
            if (depth + 1 > MAX_INCLUDE_DEPTH) fail("maximum include depth reached");
            const text = std.Io.Dir.cwd().readFileAlloc(st.io, inc, st.gpa, .limited(1 << 20)) catch fail("cannot read include file");
            try preprocess(st, text, depth + 1);
            continue;
        }
        if (matchDefine(line)) |def| {
            if (def.params) |p| {
                if (st.macros.contains(def.name)) fail("illegal macro redefinition");
                try st.macros.put(def.name, .{ .params = try parseParameters(st, p), .expr = def.expr });
            } else {
                if (st.constants.contains(def.name)) fail("illegal constant redefinition");
                try st.constants.put(def.name, def.expr);
            }
            continue;
        }
        try expandLiteral(st, line);
        if (n + 1 < lines.items.len or ends_with_newline) try st.out.append(st.gpa, '\n');
    }
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();
    var st = State{
        .gpa = gpa,
        .io = init.io,
        .constants = std.StringHashMap([]const u8).init(gpa),
        .macros = std.StringHashMap(Macro).init(gpa),
        .out = .empty,
    };
    var args = try std.process.Args.Iterator.initAllocator(init.minimal.args, gpa);
    _ = args.next();
    const infile = args.next() orelse "rsc/input.txt";
    const source = std.Io.Dir.cwd().readFileAlloc(init.io, infile, gpa, .limited(1 << 20)) catch fail("cannot read input file");
    try preprocess(&st, source, 0);

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll(st.out.items);
    try w.flush();
}
