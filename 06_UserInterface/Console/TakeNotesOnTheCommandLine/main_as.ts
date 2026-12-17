// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads and appends notes.txt through WASI calls on the preopened directory (fd 3).
import { path_open, fd_read, fd_write, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

function openFile(name: string, oflags: u16, rights: u64, fdflags: u16): i32 {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, oflags, rights, 0, fdflags, fdPtr);
  if (err != 0) return -1;
  return load<u32>(fdPtr);
}

function readTextFile(name: string): string {
  const fd = openFile(name, 0, 2, 0);
  if (fd < 0) return "";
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

// create the file if needed (oflags 1), append mode (fdflags 1), right fd_write (64)
function appendTextFile(name: string, text: string): void {
  const fd = openFile(name, 1, 64, 1);
  if (fd < 0) return;
  const data = String.UTF8.encode(text);
  const vec = new iovec();
  vec.buf = changetype<usize>(data);
  vec.buf_len = data.byteLength;
  fd_write(fd, changetype<usize>(vec), 1, memory.data(4));
  fd_close(fd);
}

const args = process.argv;
if (args.length == 1) {
  process.stdout.write(readTextFile("notes.txt"));
} else {
  const stamp = new Date(Date.now()).toISOString().slice(0, 19);
  let words = "";
  for (let i = 1; i < args.length; i++) {
    if (i > 1) words += " ";
    words += args[i];
  }
  appendTextFile("notes.txt", stamp + "\n\t" + words + "\n");
}
