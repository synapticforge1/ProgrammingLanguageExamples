const maxChar = 128;

class Node {
    children: Node[];
    suffixLink: Node;
    start: number;
    end: number;
    suffixIndex: number;

    constructor(start: number, end: number) {
        this.children = new Array<Node>(maxChar);
        this.suffixLink = root;
        this.start = start;
        this.end = end;
        this.suffixIndex = -1;
    }
}

let text: string;
let root: Node;
let lastNewNode: Node;
let activeNode: Node;
let activeEdge = -1;
let activeLength = 0;
let remainingSuffixCount = 0;
let leafEnd = -1;
let rootEnd: number;
let splitEnd: number;
let size = -1;

function newNode(start: number, end: number): Node {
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
    return n.end - n.start + 1;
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
    leafEnd = pos;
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
            const temp = next.start + activeLength - 1;
            splitEnd = temp;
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
            activeNode = activeNode.suffixLink;
        }
    }
}

function setSuffixIndexByDFS(n: Node, labelHeight: number): void {
    if (n === null) {
        return;
    }
    if (n.start !== -1) {
        // Do something
    }
    let leaf = 1;
    for (let i = 0; i < maxChar; i++) {
        if (n.children[i] !== null) {
            leaf = 0;
            setSuffixIndexByDFS(n.children[i], labelHeight + edgeLength(n.children[i]));
        }
    }
    if (leaf === 1) {
        n.suffixIndex = size - labelHeight;
        // Do something
    }
}

function buildSuffixTree(): void {
    size = text.length;
    const temp = -1;
    rootEnd = temp;
    root = newNode(-1, rootEnd);
    activeNode = root;
    for (let i = 0; i < size; i++) {
        extendSuffixTree(i);
    }
    const labelHeight = 0;
    setSuffixIndexByDFS(root, labelHeight);
}

function doTraversal(n: Node, labelHeight: number, maxHeight: number, substringStartIndex: number): void {
    if (n === null) {
        return;
    }
    if (n.suffixIndex === -1) {
        for (let i = 0; i < maxChar; i++) {
            if (n.children[i] !== null) {
                doTraversal(n.children[i], labelHeight + edgeLength(n.children[i]),
                    maxHeight, substringStartIndex);
            }
        }
    } else if (n.suffixIndex > -1 && maxHeight < labelHeight - edgeLength(n)) {
        maxHeight = labelHeight - edgeLength(n);
        substringStartIndex = n.suffixIndex;
    }
}

function getLongestRepeatedSubstring(s: string): void {
    let maxHeight = 0;
    let substringStartIndex = 0;
    doTraversal(root, 0, maxHeight, substringStartIndex);
    if (s === "") {
        console.log(`  ${text} is: `);
    } else {
        console.log(`  ${s} is: `);
    }
    let k = 0;
    for (; k < maxHeight; k++) {
        console.log(text[k + substringStartIndex]);
    }
    if (k === 0) {
        console.log("No repeated substring");
    }
    console.log();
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
const pi = Math.PI.toFixed(325);
let piStr = pi.toString();
piStr = piStr.substring(2);
const numbers = [1e3, 1e4, 1e5];
maxChar = 58;
for (const number of numbers) {
    const start = Date.now();
    text = piStr.substring(0, number) + "$";
    buildSuffixTree();
    getLongestRepeatedSubstring(`first ${number} d.p. of Pi`);
    const elapsed = Date.now() - start;
    console.log(`  (this took ${elapsed}ms)\n\n`);
}