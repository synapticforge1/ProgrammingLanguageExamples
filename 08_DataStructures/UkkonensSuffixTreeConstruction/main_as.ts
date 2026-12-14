// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI.
function readFileBytes(name: string): Uint8Array {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return new Uint8Array(0);
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let all = new Uint8Array(0);
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = <i32>load<u32>(nreadPtr);
    if (n == 0) break;
    const bigger = new Uint8Array(all.length + n);
    bigger.set(all, 0);
    memory.copy(bigger.dataStart + all.length, changetype<usize>(buf), <usize>n);
    all = bigger;
  }
  fd_close(fd);
  return all;
}

const LEAF: i32 = -2; // an end of LEAF means "the current leafEnd"

let maxChar: i32 = 128;
let text: Uint8Array = new Uint8Array(0);
let size: i32 = 0;

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
let startA: Int32Array = new Int32Array(0);
let endA: Int32Array = new Int32Array(0);
let linkA: Int32Array = new Int32Array(0);
let sidxA: Int32Array = new Int32Array(0);
let child: Int32Array = new Int32Array(0);
let nodeCount: i32 = 0;

let root: i32 = 0;
let lastNewNode: i32 = -1;
let activeNode: i32 = 0;
let activeEdge: i32 = -1;
let activeLength: i32 = 0;
let remainingSuffixCount: i32 = 0;
let leafEnd: i32 = -1;
let maxHeight: i32 = 0;
let substringStartIndex: i32 = 0;

function newNode(start: i32, end: i32): i32 {
  const n = nodeCount++;
  startA[n] = start;
  endA[n] = end;
  linkA[n] = root;
  sidxA[n] = -1;
  return n;
}

function edgeLength(n: i32): i32 {
  if (n == root) return 0;
  const e = endA[n] == LEAF ? leafEnd : endA[n];
  return e - startA[n] + 1;
}

function walkDown(curr: i32): bool {
  const len = edgeLength(curr);
  if (activeLength >= len) {
    activeEdge += len;
    activeLength -= len;
    activeNode = curr;
    return true;
  }
  return false;
}

function extendSuffixTree(pos: i32): void {
  const c = <i32>text[pos];
  leafEnd = pos;
  remainingSuffixCount++;
  lastNewNode = -1;
  while (remainingSuffixCount > 0) {
    if (activeLength == 0) activeEdge = pos;
    const idx = activeNode * maxChar + <i32>text[activeEdge];
    if (child[idx] == 0) {
      child[idx] = newNode(pos, LEAF);
      if (lastNewNode != -1) {
        linkA[lastNewNode] = activeNode;
        lastNewNode = -1;
      }
    } else {
      const next = child[idx];
      if (walkDown(next)) continue;
      if (<i32>text[startA[next] + activeLength] == c) {
        if (lastNewNode != -1 && activeNode != root) {
          linkA[lastNewNode] = activeNode;
          lastNewNode = -1;
        }
        activeLength++;
        break;
      }
      const split = newNode(startA[next], startA[next] + activeLength - 1);
      child[activeNode * maxChar + <i32>text[activeEdge]] = split;
      child[split * maxChar + c] = newNode(pos, LEAF);
      startA[next] += activeLength;
      child[split * maxChar + <i32>text[startA[next]]] = next;
      if (lastNewNode != -1) linkA[lastNewNode] = split;
      lastNewNode = split;
    }
    remainingSuffixCount--;
    if (activeNode == root && activeLength > 0) {
      activeLength--;
      activeEdge = pos - remainingSuffixCount + 1;
    } else if (activeNode != root) {
      activeNode = linkA[activeNode];
    }
  }
}

function setSuffixIndexByDFS(n: i32, labelHeight: i32): void {
  let isLeaf = true;
  for (let i = 0; i < maxChar; i++) {
    const c = child[n * maxChar + i];
    if (c != 0) {
      isLeaf = false;
      setSuffixIndexByDFS(c, labelHeight + edgeLength(c));
    }
  }
  if (isLeaf) sidxA[n] = size - labelHeight;
}

function buildSuffixTree(s: Uint8Array, alphabet: i32): void {
  text = s;
  maxChar = alphabet;
  size = s.length;
  const maxNodes = 2 * size + 2;
  startA = new Int32Array(maxNodes);
  endA = new Int32Array(maxNodes);
  linkA = new Int32Array(maxNodes);
  sidxA = new Int32Array(maxNodes);
  child = new Int32Array(maxNodes * maxChar);
  nodeCount = 0;
  root = 0;
  root = newNode(-1, -1);
  activeNode = root;
  activeEdge = -1;
  activeLength = 0;
  remainingSuffixCount = 0;
  leafEnd = -1;
  for (let i = 0; i < size; i++) extendSuffixTree(i);
  setSuffixIndexByDFS(root, 0);
}

function doTraversal(n: i32, labelHeight: i32): void {
  if (sidxA[n] == -1) {
    for (let i = 0; i < maxChar; i++) {
      const c = child[n * maxChar + i];
      if (c != 0) doTraversal(c, labelHeight + edgeLength(c));
    }
  } else if (sidxA[n] > -1 && maxHeight < labelHeight - edgeLength(n)) {
    maxHeight = labelHeight - edgeLength(n);
    substringStartIndex = sidxA[n];
  }
}

function slice(start: i32, len: i32): string {
  return String.UTF8.decodeUnsafe(text.dataStart + <usize>start, <usize>len);
}

function getLongestRepeatedSubstring(label: string): void {
  maxHeight = 0;
  substringStartIndex = 0;
  doTraversal(root, 0);
  const shown = label.length == 0 ? slice(0, size) : label;
  if (maxHeight == 0) {
    console.log("  " + shown + " is: No repeated substring");
  } else {
    console.log("  " + shown + " is: " + slice(substringStartIndex, maxHeight));
  }
}

function toBytes(s: string): Uint8Array {
  return Uint8Array.wrap(String.UTF8.encode(s));
}

const tests: string[] = [
  "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
  "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$",
];
console.log("Longest Repeated Substring in:\n");
for (let i = 0; i < tests.length; i++) {
  buildSuffixTree(toBytes(tests[i]), 128);
  getLongestRepeatedSubstring("");
}
console.log("");

const piBytes = readFileBytes("piDigits.txt");
const numbers: i32[] = [1000, 10000, 100000];
for (let k = 0; k < numbers.length; k++) {
  const number = numbers[k];
  const start = Date.now();
  const s = new Uint8Array(number + 1);
  for (let i = 0; i < number; i++) s[i] = piBytes[i];
  s[number] = 36; // '$'
  buildSuffixTree(s, 58);
  getLongestRepeatedSubstring("first " + number.toString() + " d.p. of Pi");
  process.stderr.write("  (this took " + (Date.now() - start).toString() + "ms)\n");
}
console.log("\nTimings are written to stderr.");
