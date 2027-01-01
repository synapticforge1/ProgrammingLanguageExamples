// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy of rsc/input_original.txt in a fresh work_ts/ folder (removed at the end), prints the name input.txt and no path, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
// Changed (D92): Node's standard library replaces Deno's.
import { existsSync } from "node:fs";
import { copyFile, mkdir, readFile, rm, writeFile } from "node:fs/promises";
import process from "node:process";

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
    console.log(`${baseName(fileName)} does not exist`);
    return;
  }

  const content = await readFile(fileName, "utf8");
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

  await writeFile(fileName, text);
}

// @ts-ignore
async function removeWork(work: string): Promise<void> {
  for (let i = 0; i < 50; i++) {
    await rm(work, { recursive: true }).catch(() => {});
    if (!existsSync(work)) return;
    await new Promise((r) => setTimeout(r, 20));
  }
  throw new Error(`cannot remove ${work}`);
}

function baseName(path: string): string {
  return path.substring(path.lastIndexOf("/") + 1);
}

/**
 * Prints the contents of a file.
 */
async function printFile(fileName: string, message: string): Promise<void> {
  if (!existsSync(fileName)) {
    console.log(`${baseName(fileName)} does not exist`);
    return;
  }

  const content = await readFile(fileName, "utf8");
  console.log(`\nContents of ${baseName(fileName)} ${message}:`);
  console.log(content.trim());
}

async function main() {
  // Accepts a CLI argument, or works on a copy of the input in work_ts/ (D82)
  const arg = process.argv.slice(2)[0];
  const work = "work_ts";
  const fileArg = arg || work + "/input.txt";
  if (!arg) {
    await removeWork(work);
    await mkdir(work, { recursive: true });
    await copyFile("rsc/input_original.txt", fileArg);
  }
  
  await printFile(fileArg, "before removal");
  await removeLines(fileArg, 2, 3);
  await printFile(fileArg, "after removal of 3 lines starting from the second");
  if (!arg) {
    await removeWork(work);
  }
}

main();
