// @ts-ignore
import { exists } from "jsr:@std/fs";
// @ts-ignore
import * as path from "jsr:@std/path";

async function truncateFile(fileName: string, newSize: number): Promise<void> {
    try {
        // Check if file exists before proceeding
        if (!(await exists(fileName))) {
            console.error("File does not exist.");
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
            console.log(`Successfully truncated to ${newSize} bytes.`);
        }
    } catch (ex: unknown) {
        if (ex instanceof Error) {
            console.error(ex.message);
        }
    }
}

// Main execution
const cwd = path.dirname(path.fromFileUrl(import.meta.url));
const targetPath = path.join(cwd, "/rsc/test.txt");

await truncateFile(targetPath, 10);