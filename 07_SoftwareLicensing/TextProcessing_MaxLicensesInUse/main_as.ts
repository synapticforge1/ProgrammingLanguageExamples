// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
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

let outCount: i32 = 0;
let maxOut: i32 = -1;
let maxTimes: string[] = [];

const jobs: string[] = readTextFile("mlijobs.txt").split("\n");

for (let i = 0; i < jobs.length; i++) {
  const job = jobs[i];
  if (job.length == 0) continue;
  outCount += job.includes("OUT") ? 1 : -1;
  if (outCount > maxOut) {
    maxOut = outCount;
    maxTimes = [];
  }
  if (outCount == maxOut) {
    const parts = job.split(" ");
    if (parts.length > 3) maxTimes.push(parts[3]);
  }
}

console.log("Maximum simultaneous license use is " + maxOut.toString() + " at the following times:");
for (let i = 0; i < maxTimes.length; i++) {
  console.log("  " + maxTimes[i]);
}
