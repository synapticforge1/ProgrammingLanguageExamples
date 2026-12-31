// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const LEAF: i32 = -2; // an end of LEAF means "the current leafEnd"

var gpa: std.mem.Allocator = undefined;
var maxChar: usize = 128;
var text: []const u8 = "";
var size: i32 = 0;

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
var startA: []i32 = &.{};
var endA: []i32 = &.{};
var linkA: []i32 = &.{};
var sidxA: []i32 = &.{};
var child: []i32 = &.{};
var nodeCount: i32 = 0;

var root: i32 = 0;
var lastNewNode: i32 = -1;
var activeNode: i32 = 0;
var activeEdge: i32 = -1;
var activeLength: i32 = 0;
var remainingSuffixCount: i32 = 0;
var leafEnd: i32 = -1;

fn u(n: i32) usize {
    return @intCast(n);
}

fn slot(n: i32, c: u8) *i32 {
    return &child[u(n) * maxChar + c];
}

fn newNode(start: i32, end: i32) i32 {
    const n = nodeCount;
    nodeCount += 1;
    startA[u(n)] = start;
    endA[u(n)] = end;
    linkA[u(n)] = root;
    sidxA[u(n)] = -1;
    return n;
}

fn edgeLength(n: i32) i32 {
    if (n == root) return 0;
    const e = if (endA[u(n)] == LEAF) leafEnd else endA[u(n)];
    return e - startA[u(n)] + 1;
}

fn walkDown(curr: i32) bool {
    const len = edgeLength(curr);
    if (activeLength >= len) {
        activeEdge += len;
        activeLength -= len;
        activeNode = curr;
        return true;
    }
    return false;
}

fn extendSuffixTree(pos: i32) void {
    const c = text[u(pos)];
    leafEnd = pos;
    remainingSuffixCount += 1;
    lastNewNode = -1;
    while (remainingSuffixCount > 0) {
        if (activeLength == 0) activeEdge = pos;
        const s = slot(activeNode, text[u(activeEdge)]);
        if (s.* == 0) {
            s.* = newNode(pos, LEAF);
            if (lastNewNode != -1) {
                linkA[u(lastNewNode)] = activeNode;
                lastNewNode = -1;
            }
        } else {
            const next = s.*;
            if (walkDown(next)) continue;
            if (text[u(startA[u(next)] + activeLength)] == c) {
                if (lastNewNode != -1 and activeNode != root) {
                    linkA[u(lastNewNode)] = activeNode;
                    lastNewNode = -1;
                }
                activeLength += 1;
                break;
            }
            const split = newNode(startA[u(next)], startA[u(next)] + activeLength - 1);
            slot(activeNode, text[u(activeEdge)]).* = split;
            slot(split, c).* = newNode(pos, LEAF);
            startA[u(next)] += activeLength;
            slot(split, text[u(startA[u(next)])]).* = next;
            if (lastNewNode != -1) linkA[u(lastNewNode)] = split;
            lastNewNode = split;
        }
        remainingSuffixCount -= 1;
        if (activeNode == root and activeLength > 0) {
            activeLength -= 1;
            activeEdge = pos - remainingSuffixCount + 1;
        } else if (activeNode != root) {
            activeNode = linkA[u(activeNode)];
        }
    }
}

fn setSuffixIndexByDFS(n: i32, labelHeight: i32) void {
    var leaf = true;
    var i: usize = 0;
    while (i < maxChar) : (i += 1) {
        const c = child[u(n) * maxChar + i];
        if (c != 0) {
            leaf = false;
            setSuffixIndexByDFS(c, labelHeight + edgeLength(c));
        }
    }
    if (leaf) sidxA[u(n)] = size - labelHeight;
}

fn buildSuffixTree(s: []const u8, alphabet: usize) !void {
    text = s;
    maxChar = alphabet;
    size = @intCast(s.len);
    const maxNodes: usize = 2 * s.len + 2;
    startA = try gpa.alloc(i32, maxNodes);
    endA = try gpa.alloc(i32, maxNodes);
    linkA = try gpa.alloc(i32, maxNodes);
    sidxA = try gpa.alloc(i32, maxNodes);
    child = try gpa.alloc(i32, maxNodes * maxChar);
    @memset(child, 0);
    nodeCount = 0;
    root = 0;
    root = newNode(-1, -1);
    activeNode = root;
    activeEdge = -1;
    activeLength = 0;
    remainingSuffixCount = 0;
    leafEnd = -1;
    var i: i32 = 0;
    while (i < size) : (i += 1) extendSuffixTree(i);
    setSuffixIndexByDFS(root, 0);
}

fn freeSuffixTree() void {
    gpa.free(startA);
    gpa.free(endA);
    gpa.free(linkA);
    gpa.free(sidxA);
    gpa.free(child);
}

var maxHeight: i32 = 0;
var substringStartIndex: i32 = 0;

fn doTraversal(n: i32, labelHeight: i32) void {
    if (sidxA[u(n)] == -1) {
        var i: usize = 0;
        while (i < maxChar) : (i += 1) {
            const c = child[u(n) * maxChar + i];
            if (c != 0) doTraversal(c, labelHeight + edgeLength(c));
        }
    } else if (sidxA[u(n)] > -1 and maxHeight < labelHeight - edgeLength(n)) {
        maxHeight = labelHeight - edgeLength(n);
        substringStartIndex = sidxA[u(n)];
    }
}

fn getLongestRepeatedSubstring(w: *std.Io.Writer, label: []const u8) !void {
    maxHeight = 0;
    substringStartIndex = 0;
    doTraversal(root, 0);
    try w.print("  {s} is: ", .{if (label.len == 0) text else label});
    if (maxHeight == 0) {
        try w.writeAll("No repeated substring");
    } else {
        try w.writeAll(text[u(substringStartIndex)..u(substringStartIndex + maxHeight)]);
    }
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    gpa = init.gpa;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var ebuf: [256]u8 = undefined;
    var ew: std.Io.File.Writer = .init(.stderr(), init.io, &ebuf);
    const e = &ew.interface;

    const tests = [_][]const u8{
        "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
        "ATCGATCGA$",     "banana$",     "abcpqrabpqpq$", "pqrpqpqabab$",
    };
    try w.writeAll("Longest Repeated Substring in:\n\n");
    for (tests) |t| {
        try buildSuffixTree(t, 128);
        try getLongestRepeatedSubstring(w, "");
        freeSuffixTree();
    }
    try w.writeAll("\n");

    const piStr = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/piDigits.txt", gpa, .unlimited);
    defer gpa.free(piStr);
    const numbers = [_]usize{ 1000, 10000, 100000 };
    for (numbers) |number| {
        const start = std.Io.Timestamp.now(init.io, .awake);
        const s = try gpa.alloc(u8, number + 1);
        defer gpa.free(s);
        @memcpy(s[0..number], piStr[0..number]);
        s[number] = '$';
        var lbuf: [64]u8 = undefined;
        const label = try std.fmt.bufPrint(&lbuf, "first {d} d.p. of Pi", .{number});
        try buildSuffixTree(s, 58);
        try getLongestRepeatedSubstring(w, label);
        freeSuffixTree();
        const elapsed = start.durationTo(std.Io.Timestamp.now(init.io, .awake));
        try e.print("  (this took {d}ms)\n", .{@divTrunc(elapsed.toNanoseconds(), 1_000_000)});
        try e.flush();
    }
    try w.writeAll("\nTimings are written to stderr.\n");
    try w.flush();
}
