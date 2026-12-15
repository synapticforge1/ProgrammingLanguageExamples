// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not. Stdin is read through WASI fd_read (file descriptor 0).
import { fd_read, iovec } from "bindings/wasi_snapshot_preview1";

// Query returns the message when it fits in capacity bytes, else an empty string.
function query(capacity: i32): string {
  const message = "Here am I";
  return capacity < message.length ? "" : message;
}

// Read stdin (one WASI read: the host writes the whole line before closing the pipe).
function readStdin(): string {
  const chunk: i32 = 64;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  vec.buf = changetype<usize>(buf);
  vec.buf_len = chunk;
  if (fd_read(0, changetype<usize>(vec), 1, nreadPtr) != 0) return "";
  const n = load<u32>(nreadPtr);
  return String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
}

const line = readStdin().trim();
if (line.length > 0) {
  const reply = query(I32.parseInt(line));
  if (reply.length > 0) console.log(reply);
}
