// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); the file is written with WASI calls, as AssemblyScript has no file API. Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_write, fd_close } from "bindings/wasi_snapshot_preview1";

// Write text to a file in the preopened directory (fd 3), creating or truncating it.
function writeTextFile(path: string, text: string): bool {
  const p = String.UTF8.encode(path);
  const data = String.UTF8.encode(text);
  const out = memory.data(4);
  // oflags CREAT (1) | TRUNC (8); rights: all 30 WASI rights bits
  let err = path_open(3, 0, changetype<usize>(p), p.byteLength, 9, 0x3FFFFFFF, 0x3FFFFFFF, 0, out);
  if (err != 0) return false;
  const fd = load<u32>(out);
  // one iovec: pointer and length
  const iov = memory.data(8);
  store<usize>(iov, changetype<usize>(data));
  store<usize>(iov, data.byteLength, sizeof<usize>());
  err = fd_write(fd, iov, 1, out);
  fd_close(fd);
  return err == 0;
}

// 1. Data (y held as integer tenths so all arithmetic is integer)
const xData: i32[] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
const yData: i32[] = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800];

// 2. Prepare the SVG
const px: i32[] = [];
const py: i32[] = [];
for (let i = 0; i < xData.length; i++) {
  px.push(40 + 36 * xData[i]);
  py.push(260 - (yData[i] * 12 + 50) / 100);
}

const lines: string[] = [
  '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="300" viewBox="0 0 400 300">',
  '<rect width="400" height="300" fill="white"/>',
  '<line x1="40" y1="260" x2="380" y2="260" stroke="black"/>',
  '<line x1="40" y1="260" x2="40" y2="20" stroke="black"/>',
];
for (let i = 0; i < xData.length; i++) {
  lines.push('<text x="' + (40 + 36 * xData[i]).toString() + '" y="276" font-size="11" text-anchor="middle">' + xData[i].toString() + '</text>');
}
for (let v = 0; v <= 200; v += 50) {
  lines.push('<text x="34" y="' + (260 - (v * 12) / 10 + 4).toString() + '" font-size="11" text-anchor="end">' + v.toString() + '</text>');
}
let points = "";
for (let i = 0; i < px.length; i++) {
  points += (i > 0 ? " " : "") + px[i].toString() + "," + py[i].toString();
}
lines.push('<polyline fill="none" stroke="blue" points="' + points + '"/>');
for (let i = 0; i < px.length; i++) {
  lines.push('<circle cx="' + px[i].toString() + '" cy="' + py[i].toString() + '" r="3" fill="red"/>');
}
lines.push("</svg>");

// 3. Output
if (!writeTextFile("plot.svg", lines.join("\n") + "\n")) {
  process.exit(1);
}
console.log("Wrote plot.svg with " + xData.length.toString() + " points");
