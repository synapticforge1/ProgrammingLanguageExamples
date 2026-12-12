// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI, as bytes.
function readBytes(name: string): Uint8Array {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return new Uint8Array(0);
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let data = new Uint8Array(1 << 22);
  let len: i32 = 0;
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = <i32>load<u32>(nreadPtr);
    if (n == 0) break;
    if (len + n > data.length) {
      const bigger = new Uint8Array(data.length * 2);
      bigger.set(data);
      data = bigger;
    }
    memory.copy(changetype<usize>(data.buffer) + len, changetype<usize>(buf), n);
    len += n;
  }
  fd_close(fd);
  return data.subarray(0, len);
}

// Like Python's \w for this text: letters, digits and '_' (Latin-1 and Latin Extended-A letters, vulgar fractions).
function isWord(c: i32): bool {
  if (c < 0x80) {
    return (c >= 0x30 && c <= 0x39) || (c >= 0x61 && c <= 0x7a) || (c >= 0x41 && c <= 0x5a) || c == 0x5f;
  }
  if (c == 0xaa || c == 0xb5 || c == 0xba || c == 0xb2 || c == 0xb3 || c == 0xb9 || (c >= 0xbc && c <= 0xbe)) return true;
  return (c >= 0xc0 && c <= 0xff && c != 0xd7 && c != 0xf7) || (c >= 0x100 && c <= 0x17f);
}

function toLower(c: i32): i32 {
  if (c >= 0x41 && c <= 0x5a) return c + 32;
  if ((c >= 0xc0 && c <= 0xde && c != 0xd7) || c == 0x152) return c == 0x152 ? 0x153 : c + 32;
  return c;
}

function padStart(s: string, width: i32): string {
  let r = s;
  while (r.length < width) r = " " + r;
  return r;
}

// Words in first-seen order, with their counts (the ordered Map keys give the tie order).
const counts = new Map<string, i32>();
const words: string[] = [];
const freq: i32[] = [];

function addWord(cur: i32[]): void {
  const w = String.fromCharCodes(cur);
  if (counts.has(w)) {
    const i = counts.get(w);
    freq[i] = freq[i] + 1;
  } else {
    counts.set(w, words.length);
    words.push(w);
    freq.push(1);
  }
}

function byCount(a: i32, b: i32): i32 {
  if (freq[a] != freq[b]) return freq[b] - freq[a];
  return a - b; // first-seen order breaks ties
}

const text = readBytes("rsc/les_mis_135-0.txt");
const n = text.length;
let cur: i32[] = [];
let i: i32 = 0;
while (i < n) {
  let c: i32 = text[i++];
  let extra: i32 = c >= 0xf0 ? 3 : c >= 0xe0 ? 2 : c >= 0xc0 ? 1 : 0;
  if (extra > 0) {
    c &= 0x3f >> extra;
    while (extra > 0 && i < n) {
      c = (c << 6) | (text[i++] & 0x3f);
      extra--;
    }
  }
  if (isWord(c)) {
    cur.push(toLower(c));
  } else if (cur.length > 0) {
    addWord(cur);
    cur = [];
  }
}
if (cur.length > 0) addWord(cur);

// Sort word numbers in decreasing order of frequency
const order: i32[] = [];
for (let k = 0; k < words.length; k++) order.push(k);
order.sort(byCount);

console.log(padStart("WORD", 10) + " " + padStart("COUNT", 6));
const top = words.length < 10 ? words.length : 10;
for (let k = 0; k < top; k++) {
  console.log(padStart(words[order[k]], 10) + " " + padStart(freq[order[k]].toString(), 6));
}
