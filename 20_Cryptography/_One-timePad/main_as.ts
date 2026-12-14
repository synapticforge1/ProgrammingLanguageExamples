// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); files are read, written and deleted with WASI calls (run with --dir .), as AssemblyScript has no file API. Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, path_unlink_file, fd_read, fd_write, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

const PAD = "pad.1tp"; // the task's Wikipedia example pad (never changed)
const COPY = "otp_demo.1tp"; // temporary working copy, deleted at the end
const MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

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

// Write text to a file in the preopened directory (fd 3), creating or truncating it.
function writeTextFile(path: string, text: string): bool {
  const p = String.UTF8.encode(path);
  const data = String.UTF8.encode(text);
  const out = memory.data(4);
  // oflags CREAT (1) | TRUNC (8); rights: all 30 WASI rights bits
  let err = path_open(3, 0, changetype<usize>(p), p.byteLength, 9, 0x3FFFFFFF, 0x3FFFFFFF, 0, out);
  if (err != 0) return false;
  const fd = load<u32>(out);
  const iov = memory.data(8);
  store<usize>(iov, changetype<usize>(data));
  store<usize>(iov, data.byteLength, sizeof<usize>());
  err = fd_write(fd, iov, 1, out);
  fd_close(fd);
  return err == 0;
}

function deleteFile(path: string): bool {
  const p = String.UTF8.encode(path);
  return path_unlink_file(3, changetype<usize>(p), p.byteLength) == 0;
}

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
function letters(s: string): string {
  let out = "";
  for (let i = 0; i < s.length; i++) {
    let c = s.charCodeAt(i);
    if (c >= 97 && c <= 122) c -= 32;
    if (c >= 65 && c <= 90) out += String.fromCharCode(c);
  }
  return out;
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
function shift(text: string, key: string, sign: i32): string {
  let out = "";
  for (let i = 0; i < text.length; i++) {
    const v = (text.charCodeAt(i) - 65 + sign * (key.charCodeAt(i) - 65) + 26) % 26;
    out += String.fromCharCode(v + 65);
  }
  return out;
}

function readLines(path: string): string[] {
  const lines = readTextFile(path).split("\n");
  lines.pop(); // text after the final newline
  return lines;
}

function writeLines(path: string, lines: string[]): void {
  writeTextFile(path, lines.join("\n") + "\n");
}

function trimEnd(s: string): string {
  let n = s.length;
  while (n > 0 && s.charCodeAt(n - 1) == 32) n--;
  return s.substring(0, n);
}

writeTextFile(COPY, readTextFile(PAD));
let lines = readLines(COPY);
let used = 0;
for (let i = 0; i < lines.length; i++) if (lines[i].startsWith("-")) used++;
console.log("Pad copy " + COPY + ": " + lines.length.toString() + " lines, " + used.toString() + " used");

const plain = letters(MESSAGE);
console.log("Message    : " + MESSAGE);
console.log("Plaintext  : " + plain);

// Use the next unused pad line: find its index and mark it used with '-'.
let idx = 0;
for (let i = 0; i < lines.length; i++) {
  if (lines[i].startsWith(" ")) {
    idx = i;
    break;
  }
}
let key = letters(lines[idx]).substring(0, plain.length);
lines[idx] = "-" + lines[idx].substring(1);
console.log("Pad line   : " + (idx + 1).toString());
console.log("Key letters: " + key);
const cipher = shift(plain, key, 1);
console.log("Ciphertext : " + cipher);
writeLines(COPY, lines);

console.log("Pad copy after encryption:");
const after = readLines(COPY);
for (let i = 0; i < after.length; i++) console.log(trimEnd(after[i]));

// The receiver's side: the same pad line, now marked used, decrypts the message.
lines = readLines(COPY);
key = letters(lines[idx]).substring(0, cipher.length);
console.log("Decrypted  : " + shift(cipher, key, -1));

deleteFile(COPY);
console.log("Pad copy deleted.");
