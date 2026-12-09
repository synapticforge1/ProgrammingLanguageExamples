// @ts-ignore
import { existsSync } from "jsr:@std/fs@1";

/**
 * Removes a specific range of lines from a file.
 */
async function removeLines(
  fileName: string, 
  startLine: number, 
  numLines: number
): Promise<void> {
  // FIXED: Changed num_lines to numLines to match the parameter name
  if (!(fileName && startLine >= 1 && numLines >= 1)) {
    throw new Error("Invalid input parameters");
  }

  if (!existsSync(fileName)) {
    console.log(`${fileName} does not exist`);
    return;
  }

  // @ts-ignore
  const content = await Deno.readTextFile(fileName);
  const lines = content.split(/\r?\n/);
  const size = lines.length;

  if (startLine > size) {
    console.log("The starting line is beyond the length of the file");
    return;
  }

  let n = numLines;
  if (startLine + numLines - 1 > size) {
    console.log("Attempting to remove some lines which are beyond the end of the file");
    n = size - startLine + 1;
  }

  // Logic matches the 1-based indexing from the original script
  lines.splice(startLine - 1, n);
  const text = lines.join("\n");

  // @ts-ignore
  await Deno.writeTextFile(fileName, text);
}

/**
 * Prints the contents of a file.
 */
async function printFile(fileName: string, message: string): Promise<void> {
  if (!existsSync(fileName)) {
    console.log(`${fileName} does not exist`);
    return;
  }

  // @ts-ignore
  const content = await Deno.readTextFile(fileName);
  console.log(`\nContents of ${fileName} ${message}:`);
  console.log(content.trim());
}

async function main() {
  // Accepts CLI argument or defaults to input_ts.txt
  // @ts-ignore
  const fileArg = Deno.args[0] || "./rsc/input_ts.txt";
  
  await printFile(fileArg, "before removal");
  await removeLines(fileArg, 2, 3);
  await printFile(fileArg, "after removal of 3 lines starting from the second");
}

// @ts-ignore
if (import.meta.main) {
  main();
}