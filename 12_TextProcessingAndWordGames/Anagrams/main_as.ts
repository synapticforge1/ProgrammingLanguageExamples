// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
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

const words: string[] = readTextFile("rsc/unixdict.txt").split("\n");

const anagramMap = new Map<string, string[]>();
const order: string[] = []; // keys in first-seen order, so the output is deterministic

for (let i = 0; i < words.length; i++) {
  const word = words[i].trim();
  if (word.length == 0) continue;
  const codes: i32[] = [];
  for (let j = 0; j < word.length; j++) codes.push(word.charCodeAt(j));
  codes.sort();
  const sortedKey: string = String.fromCharCodes(codes);
  if (!anagramMap.has(sortedKey)) {
    anagramMap.set(sortedKey, []);
    order.push(sortedKey);
  }
  anagramMap.get(sortedKey).push(word);
}

let maxCount: i32 = 0;
for (let i = 0; i < order.length; i++) {
  const n = anagramMap.get(order[i]).length;
  if (n > maxCount) maxCount = n;
}

for (let i = 0; i < order.length; i++) {
  const list = anagramMap.get(order[i]);
  if (list.length == maxCount) {
    let line = "[";
    for (let j = 0; j < list.length; j++) {
      if (j > 0) line += ", ";
      line += "'" + list[j] + "'";
    }
    console.log(line + "]");
  }
}
