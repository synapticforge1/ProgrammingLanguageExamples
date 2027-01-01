// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy in work_ts/ (removed at the end) so rsc/test.txt stays unchanged; prints before/after
// lines and fixed messages on stdout ("File not found" instead of the system message, which differs between machines).
// Removal of work_ts/ retries (Windows can briefly hold a deleted file).
// Changed (D92): Node's standard library replaces Deno's.
import { existsSync } from "node:fs";
import { copyFile, mkdir, readFile, rm, stat, truncate } from "node:fs/promises";
import * as path from "node:path";
import { fileURLToPath } from "node:url";

async function truncateFile(fileName: string, newSize: number): Promise<void> {
    try {
        // Check if file exists before proceeding
        if (!existsSync(fileName)) {
            console.log("File not found");
            return;
        }

        const stats = await stat(fileName);
        
        if (newSize >= stats.size) {
            console.log("Requested file size isn't less than existing size");
        } else {
            await truncate(fileName, newSize);
            console.log(`Truncated ${path.basename(fileName)} to ${newSize} bytes`);
        }
    } catch (ex: unknown) {
        if (ex instanceof Error) {
            console.error(ex.message);
        }
    }
}

// retries removal (Windows can briefly hold a deleted file)
async function removeWork(dir: string): Promise<void> {
    for (let i = 0; i < 50; i++) {
        await rm(dir, { recursive: true }).catch(() => {});
        try {
            if (!existsSync(dir)) return;
        } catch { /* cannot even look: still there */ }
        await new Promise((r) => setTimeout(r, 20));
    }
    await rm(dir, { recursive: true });
}

// Main execution
const cwd = path.dirname(fileURLToPath(import.meta.url));
const work = path.join(cwd, "work_ts");
await removeWork(work);
await mkdir(work, { recursive: true });
const targetPath = path.join(work, "test.txt");
await copyFile(path.join(cwd, "rsc/test.txt"), targetPath);

console.log(`before: test.txt has ${(await stat(targetPath)).size} bytes`);
await truncateFile(targetPath, 10);
console.log(`after: test.txt has ${(await stat(targetPath)).size} bytes: ${await readFile(targetPath, "utf8")}`);
await truncateFile(targetPath, 10);
await truncateFile(path.join(work, "missing.txt"), 5);
await removeWork(work);
