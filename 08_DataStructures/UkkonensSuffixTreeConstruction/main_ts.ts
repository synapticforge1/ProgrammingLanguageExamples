// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): fixes so it runs and gives the Rosetta Code results: leaf ends are shared boxes, children start as null, the traversal result is kept in module variables, and the pi digits come from rsc/piDigits.txt; timings go to stderr.
// Changed (D92): Node's standard library replaces Deno's.
import { readFileSync } from "node:fs";

let maxChar = 128;

class Node {
    children: (Node | null)[];
    suffixLink: Node | null;
    start: number;
    end: { v: number };
    suffixIndex: number;

    constructor(start: number, end: { v: number }) {
        this.children = new Array<Node | null>(maxChar).fill(null);
        this.suffixLink = root;
        this.start = start;
        this.end = end;
        this.suffixIndex = -1;
    }
}

let text: string;
let root: Node;
let lastNewNode: Node | null;
let activeNode: Node;
let activeEdge = -1;
let activeLength = 0;
let remainingSuffixCount = 0;
const leafEnd = { v: -1 };
let rootEnd: { v: number };
let splitEnd: { v: number };
let size = -1;

function newNode(start: number, end: { v: number }): Node {
    const node = new Node(start, end);
    node.suffixLink = root;
    node.start = start;
    node.end = end;
    node.suffixIndex = -1;
    return node;
}

function edgeLength(n: Node): number {
    if (n === root) {
        return 0;
    }
    return n.end.v - n.start + 1;
}

function walkDown(currNode: Node): boolean {
    if (activeLength >= edgeLength(currNode)) {
        activeEdge += edgeLength(currNode);
        activeLength -= edgeLength(currNode);
        activeNode = currNode;
        return true;
    }
    return false;
}

function extendSuffixTree(pos: number): void {
    leafEnd.v = pos;
    remainingSuffixCount++;
    lastNewNode = null;
    while (remainingSuffixCount > 0) {
        if (activeLength === 0) {
            activeEdge = pos;
        }
        if (activeNode.children[text.charCodeAt(activeEdge)] === null) {
            activeNode.children[text.charCodeAt(activeEdge)] = newNode(pos, leafEnd);
            if (lastNewNode !== null) {
                lastNewNode.suffixLink = activeNode;
                lastNewNode = null;
            }
        } else {
            const next = activeNode.children[text.charCodeAt(activeEdge)];
            if (walkDown(next)) {
                continue;
            }
            if (text.charCodeAt(next.start + activeLength) === text.charCodeAt(pos)) {
                if (lastNewNode !== null && activeNode !== root) {
                    lastNewNode.suffixLink = activeNode;
                    lastNewNode = null;
                }
                activeLength++;
                break;
            }
            splitEnd = { v: next.start + activeLength - 1 };
            const split = newNode(next.start, splitEnd);
            activeNode.children[text.charCodeAt(activeEdge)] = split;
            split.children[text.charCodeAt(pos)] = newNode(pos, leafEnd);
            next.start += activeLength;
            split.children[text.charCodeAt(next.start)] = next;
            if (lastNewNode !== null) {
                lastNewNode.suffixLink = split;
            }
            lastNewNode = split;
        }
        remainingSuffixCount--;
        if (activeNode === root && activeLength > 0) {
            activeLength--;
            activeEdge = pos - remainingSuffixCount + 1;
        } else if (activeNode !== root) {
            activeNode = activeNode.suffixLink!;
        }
    }
}

function setSuffixIndexByDFS(n: Node, labelHeight: number): void {
    if (n.start !== -1) {
        // Do something
    }
    let leaf = 1;
    for (let i = 0; i < maxChar; i++) {
        if (n.children[i] !== null) {
            leaf = 0;
            setSuffixIndexByDFS(n.children[i]!, labelHeight + edgeLength(n.children[i]!));
        }
    }
    if (leaf === 1) {
        n.suffixIndex = size - labelHeight;
        // Do something
    }
}

function buildSuffixTree(): void {
    size = text.length;
    rootEnd = { v: -1 };
    root = newNode(-1, rootEnd);
    activeNode = root;
    for (let i = 0; i < size; i++) {
        extendSuffixTree(i);
    }
    const labelHeight = 0;
    setSuffixIndexByDFS(root, labelHeight);
}

let maxHeight = 0;
let substringStartIndex = 0;

function doTraversal(n: Node, labelHeight: number): void {
    if (n.suffixIndex === -1) {
        for (let i = 0; i < maxChar; i++) {
            if (n.children[i] !== null) {
                doTraversal(n.children[i]!, labelHeight + edgeLength(n.children[i]!));
            }
        }
    } else if (n.suffixIndex > -1 && maxHeight < labelHeight - edgeLength(n)) {
        maxHeight = labelHeight - edgeLength(n);
        substringStartIndex = n.suffixIndex;
    }
}

function getLongestRepeatedSubstring(s: string): void {
    maxHeight = 0;
    substringStartIndex = 0;
    doTraversal(root, 0);
    let line = `  ${s === "" ? text : s} is: `;
    if (maxHeight === 0) {
        line += "No repeated substring";
    } else {
        line += text.substring(substringStartIndex, substringStartIndex + maxHeight);
    }
    console.log(line);
}

const tests = [
    "GEEKSFORGEEKS$",
    "AAAAAAAAAA$",
    "ABCDEFG$",
    "ABABABA$",
    "ATCGATCGA$",
    "banana$",
    "abcpqrabpqpq$",
    "pqrpqpqabab$",
];
console.log("Longest Repeated Substring in:\n");
for (const test of tests) {
    text = test;
    buildSuffixTree();
    getLongestRepeatedSubstring("");
}
console.log();
const piStr = readFileSync("rsc/piDigits.txt", "utf8").trim();
const numbers = [1e3, 1e4, 1e5];
maxChar = 58;
for (const number of numbers) {
    const start = Date.now();
    text = piStr.substring(0, number) + "$";
    buildSuffixTree();
    getLongestRepeatedSubstring(`first ${number} d.p. of Pi`);
    const elapsed = Date.now() - start;
    console.error(`  (this took ${elapsed}ms)`);
}
console.log("\nTimings are written to stderr.");
