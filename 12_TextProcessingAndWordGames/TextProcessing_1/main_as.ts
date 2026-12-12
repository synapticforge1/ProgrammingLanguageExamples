// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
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

function isSpace(c: i32): bool {
  return c == 32 || c == 9 || c == 13;
}

// A decimal field such as 14.900: the digits as an integer divided by a power of ten, which is the
// correctly rounded double (both operands are exact), so the sums match the other languages bit for bit.
function parseValue(s: string): f64 {
  let k = 0;
  let neg = false;
  if (s.charCodeAt(0) == 45) {
    neg = true;
    k = 1;
  }
  let v: i64 = 0;
  let scale: f64 = 1.0;
  let seenDot = false;
  for (; k < s.length; k++) {
    const c = s.charCodeAt(k);
    if (c == 46) {
      seenDot = true;
    } else {
      v = v * 10 + <i64>(c - 48);
      if (seenDot) scale *= 10.0;
    }
  }
  const r = <f64>v / scale;
  return neg ? -r : r;
}

// AssemblyScript has no toFixed: round the double's exact value to 3 decimals, ties to even,
// with integer arithmetic (values below 2^52).
function f3(x: f64): string {
  const bits = reinterpret<i64>(x);
  const negative = bits < 0;
  const ex = <i32>((bits >> 52) & 0x7ff);
  let mant = bits & 0xfffffffffffff;
  if (ex != 0) mant |= (<i64>1) << 52;
  const s = 1075 - (ex == 0 ? 1 : ex);
  let q: i64 = 0;
  if (s < 63) {
    const n = mant * 1000;
    q = n >> s;
    const r = n - (q << s);
    const half = (<i64>1) << (s - 1);
    if (r > half || (r == half && (q & 1) == 1)) q += 1;
  }
  const whole = q / 1000;
  const frac = <i32>(q % 1000);
  return (negative ? "-" : "") + whole.toString() + "." + (frac < 10 ? "00" : frac < 100 ? "0" : "") + frac.toString();
}

function padLeft(s: string, w: i32): string {
  let r = s;
  while (r.length < w) r = " " + r;
  return r;
}

function padRight(s: string, w: i32): string {
  let r = s;
  while (r.length < w) r = r + " ";
  return r;
}

const READINGS: i32 = 24;
const lines: string[] = readTextFile("rsc/readings.txt").split("\n");

let badRun: i32 = 0;
let maxRun: i32 = 0;
let maxDate = "";
let lastDate = "";
let fileSum: f64 = 0.0;
let fileAccept: i32 = 0;

for (let li = 0; li < lines.length; li++) {
  const line = lines[li];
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
  if (fields.length == 0) continue;
  const date = fields[0];
  lastDate = date;
  if (fields.length != 49) {
    console.log("Line:  " + date + " does not have 49 fields and has been ignored");
    continue;
  }
  let accept: i32 = 0;
  let total: f64 = 0.0;
  for (let i = 1; i < fields.length; i += 2) {
    if (I32.parseInt(fields[i + 1]) > 0) {
      total += parseValue(fields[i]);
      accept++;
      if (maxRun < badRun) {
        maxRun = badRun;
        maxDate = date;
      }
      badRun = 0;
    } else {
      badRun++;
    }
  }
  const avg: f64 = accept > 0 ? total / <f64>accept : 0.0;
  console.log(
    "Line:  " + date + "  Reject: " + padLeft((READINGS - accept).toString(), 2) +
    "  Accept: " + padLeft(accept.toString(), 2) +
    "  Line_tot: " + padLeft(f3(total), 7) +
    "  Line_avg: " + padLeft(f3(avg), 7)
  );
  fileSum += total;
  fileAccept += accept;
}

if (badRun > maxRun) {
  maxRun = badRun;
  maxDate = lastDate;
}

const average: f64 = fileAccept > 0 ? fileSum / <f64>fileAccept : 0.0;
console.log("");
console.log("File     = readings.txt");
console.log("Total    = " + padLeft(f3(fileSum), 7));
console.log("Readings = " + fileAccept.toString());
console.log("Average  = " + padRight(f3(average), 7));
console.log("");
console.log("Maximum run of " + maxRun.toString() + " consecutive false readings");
console.log("ends at line starting with date: " + maxDate);
