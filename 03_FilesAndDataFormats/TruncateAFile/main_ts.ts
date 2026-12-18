// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy in work_ts/ (removed at the end) so rsc/test.txt stays unchanged; prints before/after
// lines and fixed messages on stdout ("File not found" instead of the system message, which differs between machines).
// Removal of work_ts/ retries (Windows can briefly hold a deleted file).
// @ts-ignore
import { exists } from "jsr:@std/fs";
// @ts-ignore
import * as path from "jsr:@std/path";

async function truncateFile(fileName: string, newSize: number): Promise<void> {
    try {
        // Check if file exists before proceeding
        if (!(await exists(fileName))) {
            console.log("File not found");
            return;
        }

        // @ts-ignore
        const stats = await Deno.stat(fileName);
        
        if (newSize >= stats.size) {
            console.log("Requested file size isn't less than existing size");
        } else {
            // Deno.truncate is a top-level standard API for file manipulation
            // @ts-ignore
            await Deno.truncate(fileName, newSize);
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
        // @ts-ignore
        await Deno.remove(dir, { recursive: true }).catch(() => {});
        try {
            if (!(await exists(dir))) return;
        } catch { /* cannot even look: still there */ }
        await new Promise((r) => setTimeout(r, 20));
    }
    // @ts-ignore
    await Deno.remove(dir, { recursive: true });
}

// Main execution
const cwd = path.dirname(path.fromFileUrl(import.meta.url));
const work = path.join(cwd, "work_ts");
await removeWork(work);
// @ts-ignore
await Deno.mkdir(work, { recursive: true });
const targetPath = path.join(work, "test.txt");
// @ts-ignore
await Deno.copyFile(path.join(cwd, "rsc/test.txt"), targetPath);

// @ts-ignore
console.log(`before: test.txt has ${(await Deno.stat(targetPath)).size} bytes`);
await truncateFile(targetPath, 10);
// @ts-ignore
console.log(`after: test.txt has ${(await Deno.stat(targetPath)).size} bytes: ${await Deno.readTextFile(targetPath)}`);
await truncateFile(targetPath, 10);
await truncateFile(path.join(work, "missing.txt"), 5);
await removeWork(work);
