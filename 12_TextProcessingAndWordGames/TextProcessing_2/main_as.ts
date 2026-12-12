// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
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

// AssemblyScript has no toFixed: print a percentage with two decimals from integer arithmetic.
function percent(n: i32, total: i32): string {
  const h: i64 = <i64>Math.round((<f64>n / <f64>total) * 10000.0);
  const frac = <i32>(h % 100);
  return (h / 100).toString() + "." + (frac < 10 ? "0" : "") + frac.toString();
}

function isSpace(c: i32): bool {
  return c == 32 || c == 9 || c == 13;
}

const fileName = "rsc/readings.txt";
const lines: string[] = readTextFile(fileName).split("\n");

let count = 0;
let invalid = 0;
let allGood = 0;
const dateMap = new Map<string, i32>();
const order: string[] = []; // dates in first-seen order

for (let li = 0; li < lines.length; li++) {
  const line = lines[li];
  if (line.length == 0) continue;
  count++;
  // split on runs of whitespace
  const fields: string[] = [];
  let p = 0;
  while (p < line.length) {
    while (p < line.length && isSpace(line.charCodeAt(p))) p++;
    if (p >= line.length) break;
    let q = p;
    while (q < line.length && !isSpace(line.charCodeAt(q))) q++;
    fields.push(line.substring(p, q));
    p = q;
  }
  if (fields.length == 49) {
    const date = fields[0];
    if (dateMap.has(date)) {
      dateMap.set(date, dateMap.get(date) + 1);
    } else {
      dateMap.set(date, 1);
      order.push(date);
    }
    // flags are at indices 2, 4, ... 48 (24 values)
    let goodCount = 0;
    for (let i = 2; i < fields.length; i += 2) {
      if (I32.parseInt(fields[i]) >= 1) goodCount++;
    }
    if (goodCount == 24) allGood++;
  } else {
    invalid++;
  }
}

console.log("File = " + fileName);
console.log("");
console.log("Duplicated dates:");
for (let i = 0; i < order.length; i++) {
  const v = dateMap.get(order[i]);
  if (v > 1) console.log("  " + order[i] + " (" + v.toString() + " times)");
}
console.log("");
console.log("Total number of records   : " + count.toString());
console.log("Number of invalid records : " + invalid.toString() + " (" + percent(invalid, count) + "%)");
console.log("Number which are all good : " + allGood.toString() + " (" + percent(allGood, count) + "%)");
