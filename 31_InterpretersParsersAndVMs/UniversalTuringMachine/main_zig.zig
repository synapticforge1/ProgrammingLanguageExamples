// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Rule = struct { state: []const u8, read: u8, write: u8, dir: u8, next: []const u8 };

fn r(state: []const u8, read: u8, write: u8, dir: u8, next: []const u8) Rule {
    return .{ .state = state, .read = read, .write = write, .dir = dir, .next = next };
}

// The tape is a window of cells with the head starting in the middle; lo..hi is the part visited so far.
fn runUtm(w: *std.Io.Writer, halt: []const u8, start: []const u8, blank: u8, input: []const u8, rules: []const Rule) !void {
    var tape: [512]u8 = @splat(blank);
    var lo: usize = 256;
    var hi: usize = 256;
    var pos: usize = 256;
    for (input, 0..) |c, i| {
        tape[256 + i] = c;
        hi = 256 + i;
    }
    var st = start;
    while (true) {
        try w.print("{s} \t ", .{st});
        for (lo..hi + 1) |i| {
            if (i == pos) try w.print("[{c}] ", .{tape[i]}) else try w.print("{c} ", .{tape[i]});
        }
        try w.print("\n", .{});

        if (std.mem.eql(u8, st, halt)) break;
        var found: ?Rule = null;
        for (rules) |rule| {
            if (std.mem.eql(u8, rule.state, st) and rule.read == tape[pos]) {
                found = rule;
                break;
            }
        }
        const rule = found orelse break;

        tape[pos] = rule.write;
        if (rule.dir == 'L') pos -= 1;
        if (rule.dir == 'R') pos += 1;
        if (pos < lo) lo = pos;
        if (pos > hi) hi = pos;
        st = rule.next;
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.print("incr machine\n\n", .{});
    try runUtm(w, "qf", "q0", 'B', "111", &[_]Rule{
        r("q0", '1', '1', 'R', "q0"),
        r("q0", 'B', '1', 'S', "qf"),
    });

    try w.print("\nbusy beaver\n\n", .{});
    try runUtm(w, "halt", "a", '0', "", &[_]Rule{
        r("a", '0', '1', 'R', "b"),
        r("a", '1', '1', 'L', "c"),
        r("b", '0', '1', 'L', "a"),
        r("b", '1', '1', 'R', "b"),
        r("c", '0', '1', 'L', "b"),
        r("c", '1', '1', 'S', "halt"),
    });

    try w.print("\nsorting test\n\n", .{});
    try runUtm(w, "STOP", "A", '0', "22212212121212", &[_]Rule{
        r("A", '1', '1', 'R', "A"),
        r("A", '2', '3', 'R', "B"),
        r("A", '0', '0', 'L', "E"),
        r("B", '1', '1', 'R', "B"),
        r("B", '2', '2', 'R', "B"),
        r("B", '0', '0', 'L', "C"),
        r("C", '1', '2', 'L', "D"),
        r("C", '2', '2', 'L', "C"),
        r("C", '3', '2', 'L', "E"),
        r("D", '1', '1', 'L', "D"),
        r("D", '2', '2', 'L', "D"),
        r("D", '3', '1', 'R', "A"),
        r("E", '1', '1', 'L', "E"),
        r("E", '0', '0', 'R', "STOP"),
    });
    try w.flush();
}
