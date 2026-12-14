// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI has no network, so this program always reads the saved page utc_page.html (through WASI file calls, run with --dir .).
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

// Text between the '>' that ends the tag starting at `tag` and the next '<'; "" when absent.
function elementText(page: string, tag: string): string {
  const start = page.indexOf(tag);
  if (start < 0) return "";
  const gt = page.indexOf(">", start);
  if (gt < 0) return "";
  const lt = page.indexOf("<", gt + 1);
  if (lt < 0) return "";
  return page.substring(gt + 1, lt);
}

const page = readTextFile("utc_page.html");
const t = elementText(page, "id=ct ");
const d = elementText(page, "id=ctdat");
if (t.length == 0 || d.length == 0) {
  process.stderr.write("time not found in page\n");
  process.exit(1);
} else {
  console.log(d + " " + t + " UTC");
}
