// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes (hand-written scan).
// Reads input.txt through WASI (no argument handling, run with --dir .).
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI; null when it cannot be opened.
function readTextFile(name: string): string | null {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return null;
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

function isSpace(c: i32): bool {
  return c == 32 || c == 9 || c == 10 || c == 13 || c == 11 || c == 12;
}

const text: string = readTextFile("input.txt")!;
const key: string = 'include("';
let output: string = "";
let pos: i32 = 0;
let s: i32 = 1;
while (s <= text.length) {
  const idx = text.indexOf(key, s);
  if (idx < 0) break;
  s = idx + 1;
  if (!isSpace(text.charCodeAt(idx - 1))) continue;
  const j = idx + key.length;
  const k = text.indexOf('"', j);
  if (k < 0) break;
  if (k == j || k + 2 >= text.length || text.charCodeAt(k + 1) != 41 || !isSpace(text.charCodeAt(k + 2))) continue;
  output += text.substring(pos, idx);
  const content = readTextFile(text.substring(j, k));
  if (content === null) {
    process.stderr.write("Warning: unable to open " + text.substring(j, k) + "\n");
    output += text.substring(idx, k + 3);
  } else {
    output += content + text.substring(k + 2, k + 3);
  }
  pos = k + 3;
  s = pos + 1;
}
output += text.substring(pos);
process.stdout.write(output);
