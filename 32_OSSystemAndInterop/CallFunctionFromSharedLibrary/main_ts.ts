// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D45): loads fakeimglib.dll (or libfakeimglib.so) from EXAMPLE_BUILD_DIR instead of ./fakeimglib.so, with the runtime's own loader.
// Changed (D92): bun:ffi loads the library. Node has no such module, so there the internal openimage runs, as the task allows.
import process from "node:process";

interface FakeImgLib {
  openimage: (path: Uint8Array) => number;
}

let FakeImgLib: FakeImgLib;

const libName = process.platform === "win32" ? "fakeimglib.dll" : "libfakeimglib.so";
const libPath = `${process.env.EXAMPLE_BUILD_DIR ?? "."}/${libName}`;

try {
  const { dlopen } = await import("bun:ffi");
  const { symbols } = dlopen(libPath, {
    openimage: { args: ["ptr"], returns: "i32" },
  });
  FakeImgLib = symbols as unknown as FakeImgLib;
} catch (error) {
  let handle = -1;
  FakeImgLib = {
    openimage: (path: Uint8Array): number => {
      console.error(`internal openimage opens ${new TextDecoder().decode(path.subarray(0, -1))}`);
      return ++handle;
    }
  };
}

const pathBuffer = new TextEncoder().encode("path/to/image\0");
const handle = FakeImgLib.openimage(pathBuffer);
console.log(`opened with handle ${handle}`);
