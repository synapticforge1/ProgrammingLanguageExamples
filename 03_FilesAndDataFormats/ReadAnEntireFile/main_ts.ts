// @ts-ignore
import { dirname, fromFileUrl, join } from "jsr:@std/path";

async function main() {
  // 1. Get current directory (replaces os.path.dirname(os.path.abspath(__file__)))
  const currentFilePath = fromFileUrl(import.meta.url);
  const cwd = dirname(currentFilePath);

  // 2. Build the path and read the file
  const inputPath = join(cwd, "/rsc/input.txt");
  // @ts-ignore
  const content = await Deno.readTextFile(inputPath);

  console.log(content);
}

// @ts-ignore
if (import.meta.main) {
  main();
}