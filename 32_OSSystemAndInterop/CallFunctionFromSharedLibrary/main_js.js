// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution); uses Bun's bun:ffi. Task text: GFDL 1.3. See ATTRIBUTION.md.
import { dlopen, FFIType, ptr } from "bun:ffi";

let handle = -1;

function myOpenImage(path) {
  console.error(`internal openimage opens ${path}`);
  return ++handle;
}

const dir = process.env.EXAMPLE_BUILD_DIR || ".";
const name = process.platform === "win32" ? "fakeimglib.dll" : "libfakeimglib.so";
let imghandle;
try {
  const lib = dlopen(`${dir}/${name}`, {
    openimage: { args: [FFIType.ptr], returns: FFIType.i32 },
  });
  const path = Buffer.from("path/to/image\0");
  imghandle = lib.symbols.openimage(ptr(path));
  lib.close();
} catch (e) {
  // Either fakeimglib or openimage() is missing.
  imghandle = myOpenImage("path/to/image");
}
console.log(`opened with handle ${imghandle}`);
