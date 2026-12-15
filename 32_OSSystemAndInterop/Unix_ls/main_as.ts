// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Lists the preopened directory (fd 3, run with --dir .) through WASI fd_readdir.
import { fd_readdir } from "bindings/wasi_snapshot_preview1";

const BUF_SIZE: i32 = 65536;
const buf = new ArrayBuffer(BUF_SIZE);
const base = changetype<usize>(buf);
const usedPtr = memory.data(4);

const names: string[] = [];
if (fd_readdir(3, base, BUF_SIZE, 0, usedPtr) == 0) {
  const used = <i32>load<u32>(usedPtr);
  let pos: i32 = 0;
  // each entry: 24-byte header (next u64, ino u64, namlen u32, type u8) followed by the name
  while (pos + 24 <= used) {
    const namlen = <i32>load<u32>(base + <usize>pos + 16);
    if (pos + 24 + namlen > used) break;
    const name = String.UTF8.decodeUnsafe(base + <usize>pos + 24, <usize>namlen);
    if (name != "." && name != "..") names.push(name);
    pos += 24 + namlen;
  }
}
// default sort() compares UTF-16 code units: ordinal order for these ASCII names
names.sort();
for (let i = 0; i < names.length; i++) {
  console.log(names[i]);
}
