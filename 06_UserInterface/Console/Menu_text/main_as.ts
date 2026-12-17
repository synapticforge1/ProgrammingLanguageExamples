// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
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
let nextLine: i32 = 0;

// Parses an optionally signed run of digits; returns -1 for anything else.
function parseChoice(s: string): i32 {
  const t = s.trim();
  if (t.length == 0) return -1;
  let v: i32 = 0;
  for (let i = 0; i < t.length; i++) {
    const c = t.charCodeAt(i);
    if (c < 48 || c > 57) return -1;
    v = v * 10 + (c - 48);
    if (v > 100000) return -1;
  }
  return v;
}

function menu(lst: string[]): string {
  const n = lst.length;
  while (true) {
    out("\n   M E N U\n\n");
    for (let i = 0; i < n; i++) {
      out((i + 1).toString() + ": " + lst[i] + "\n");
    }
    out("\nEnter your choice 1 - " + n.toString() + " : ");
    if (nextLine >= lines.length - 1) return "Exit";
    const index = parseChoice(lines[nextLine]);
    nextLine++;
    if (index >= 1 && index <= n) {
      return lst[index - 1];
    }
  }
  return "";
}

const items: string[] = ["fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit"];

while (true) {
  const choice = menu(items);
  if (choice == "Exit") {
    out("\nGoodbye!\n");
    break;
  }
  out("\nYou chose : " + choice + "\n");
}
