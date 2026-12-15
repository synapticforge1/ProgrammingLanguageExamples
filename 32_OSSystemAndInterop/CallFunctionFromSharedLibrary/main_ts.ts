// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D45): loads fakeimglib.dll (or libfakeimglib.so) from EXAMPLE_BUILD_DIR instead of ./fakeimglib.so, with the built-in Deno.dlopen (the deno.land/x/plug import printed "Copying file:" lines to stdout).

interface FakeImgLib {
  openimage: (path: Uint8Array) => number;
}

let FakeImgLib: FakeImgLib;

const libName = Deno.build.os === "windows" ? "fakeimglib.dll" : "libfakeimglib.so";
const libPath = `${Deno.env.get("EXAMPLE_BUILD_DIR") ?? "."}/${libName}`;

try {
  const { symbols } = Deno.dlopen(libPath, {
    openimage: { parameters: ["buffer"], result: "i32" },
  });
  FakeImgLib = symbols as unknown as FakeImgLib;
} catch (error) {
  let handle = -1;
  FakeImgLib = {
    openimage: (path: Uint8Array): number => {
      console.error(`internal openimage opens ${new TextDecoder().decode(path)}`);
      return ++handle;
    }
  };
}

const pathBuffer = new TextEncoder().encode("path/to/image");
const handle = FakeImgLib.openimage(pathBuffer);
console.log(`opened with handle ${handle}`);
