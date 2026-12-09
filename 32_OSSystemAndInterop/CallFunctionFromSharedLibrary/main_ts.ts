import { dlopen, FetchOptions } from "https://deno.land/x/plug@1.0.1/mod.ts";

interface FakeImgLib {
  openimage: (path: Uint8Array) => number;
}

let FakeImgLib: FakeImgLib;

try {
  const { symbols } = await dlopen("./fakeimglib.so", {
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

