// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D37): the file was empty; it is now the Query process of the host-based task.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
import { readSync } from "node:fs";

function query(bufferLength: number): string {
  const message = "Here am I";
  return message.length <= bufferLength ? message : "";
}

const buf = new Uint8Array(64);
const n = readSync(0, buf);
const size = parseInt(new TextDecoder().decode(buf.subarray(0, n)).trim(), 10);
if (!Number.isNaN(size)) {
  const reply = query(size);
  if (reply.length > 0) console.log(reply);
}
