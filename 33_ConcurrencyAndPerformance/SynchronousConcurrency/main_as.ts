// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI has no threads, so the two units run on one thread: the reader hands over one line at a time and the
// printer takes it before the reader goes on, which gives the same output as the threaded versions.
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

// The printer unit: a line slot, a count, and a step that prints what the reader left in the slot.
let slot: string | null = null;
let count: i32 = 0;

function printerStep(): void {
  const line = slot;
  if (line !== null) {
    console.log(line);
    count++;
    slot = null;
  }
}

const lines: string[] = readTextFile("input.txt").split("\n");
if (lines.length > 0 && lines[lines.length - 1].length == 0) lines.pop();

// The reader unit: send a line, then let the printer run.
for (let i = 0; i < lines.length; i++) {
  slot = lines[i];
  printerStep();
}
console.log("Printed " + count.toString() + " lines.");
