// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI.
function readTextFile(name: string): string {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return "";
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let text = "";
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    text += String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
  }
  fd_close(fd);
  return text;
}

const words: string[] = [];

// Returns true if strings s1 and s2 (same length) differ by exactly one character.
function oneAway(s1: string, s2: string): bool {
  let diff: i32 = 0;
  for (let i = 0; i < s1.length; i++) {
    if (s1.charCodeAt(i) != s2.charCodeAt(i)) {
      diff++;
      if (diff > 1) return false;
    }
  }
  return diff == 1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
function wordLadder(from: string, to: string): void {
  const s = words.indexOf(from);
  const t = words.indexOf(to);
  if (s < 0) { console.log("Word '" + from + "' not in dictionary."); return; }
  if (t < 0) { console.log("Word '" + to + "' not in dictionary."); return; }
  const len = from.length;
  const count = words.length;
  const parent = new Array<i32>(count).fill(-2);
  const queue = new Array<i32>(count).fill(0);
  let head: i32 = 0;
  let tail: i32 = 0;
  parent[s] = -1;
  queue[tail++] = s;
  while (head < tail) {
    const cur = queue[head++];
    for (let i = 0; i < count; i++) {
      if (parent[i] != -2 || words[i].length != len || !oneAway(words[i], words[cur])) continue;
      parent[i] = cur;
      if (i == t) {
        const path: string[] = [];
        for (let k = i; k != -1; k = parent[k]) path.push(words[k]);
        path.reverse();
        console.log(path.join(" -> "));
        return;
      }
      queue[tail++] = i;
    }
  }
  console.log(from + " can not be turned into " + to);
}

const lines: string[] = readTextFile("rsc/unixdict.txt").split("\n");
for (let i = 0; i < lines.length; i++) {
  const w = lines[i].trim().toLowerCase();
  if (w.length > 0) words.push(w);
}

wordLadder("boy", "man");
wordLadder("girl", "lady");
wordLadder("john", "jane");
wordLadder("alien", "drool");
wordLadder("child", "adult");
