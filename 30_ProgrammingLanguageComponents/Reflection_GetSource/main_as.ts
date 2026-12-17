// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no reflection (D73), so the program reads its own source file, main_as.ts, through WASI, finds
// the definition of someFunc and prints its name, file, line and source text.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

function someFunc(): void {
  console.log("someFunc called");
}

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

const lines: string[] = readTextFile("main_as.ts").split("\n");
let found: bool = false;
for (let i = 0; i < lines.length; i++) {
  const line = lines[i];
  if (!found && line.startsWith("function someFunc(")) {
    found = true;
    console.log("Name of function : someFunc");
    console.log("Name of file     : main_as.ts");
    console.log("Line number      : " + (i + 1).toString());
    console.log("Source           :");
  }
  if (found) {
    console.log(line);
    if (line.startsWith("}")) break;
  }
}
