// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// All of stdin is read through WASI fd_read (file descriptor 0) and split into lines; output goes through fd_write.
import { fd_read, fd_write, iovec } from "bindings/wasi_snapshot_preview1";

function out(s: string): void {
  const buf = String.UTF8.encode(s);
  const vec = new iovec();
  vec.buf = changetype<usize>(buf);
  vec.buf_len = buf.byteLength;
  fd_write(1, changetype<usize>(vec), 1, memory.data(4));
}

function readAll(): string {
  const chunk: i32 = 4096;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let text = "";
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(0, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    text += String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
  }
  return text;
}

const lines: string[] = readAll().split("\n");

// Parses a run of digits (surrounding blanks allowed); returns -1 for anything else.
function parseNumber(s: string): i32 {
  const t = s.trim();
  if (t.length == 0) return -1;
  let v: i32 = 0;
  for (let i = 0; i < t.length; i++) {
    const c = t.charCodeAt(i);
    if (c < 48 || c > 57) return -1;
    v = v * 10 + (c - 48);
    if (v > 100000000) return -1;
  }
  return v;
}

out("Enter a Number: ");
const number = parseNumber(lines[0]);
if (number < 0) {
  out("Error: Please enter a valid integer for the number.\n");
} else {
  out("Enter a String: ");
  let str = lines.length > 1 ? lines[1] : "";
  if (str.endsWith("\r")) str = str.slice(0, str.length - 1);
  out("\n--- Results ---\nYour input:\n " + number.toString() + " " + str + "\n");
}
