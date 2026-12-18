// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_ts/ folder (removed at the end), creates output.txt and docs/ as the task names them, prints relative names, skips the filesystem root (it needs administrator rights), and retries removal (Windows can briefly hold a deleted file).
// Update your imports like this:
// @ts-ignore
import * as fs from 'node:fs/promises';
// @ts-ignore
import * as path from 'node:path';
// @ts-ignore
import process from 'node:process';

// Windows can briefly hold a deleted file, so removal retries.
async function removeWork(work: string) {
    for (let i = 0; i < 50; i++) {
        try { await fs.rm(work, { recursive: true, force: true }); } catch (_e) { }
        try { await fs.stat(work); } catch (_e) { return; }
        await new Promise((r) => setTimeout(r, 20));
    }
    throw new Error("cannot remove " + work);
}

async function main() {
    // __dirname isn't available in all ESM environments (like Deno or pure Node ESM)
    // Here is a more robust way to get the current directory:
    const cwd = process.cwd(); 
    const work = path.join(cwd, "work_ts");
    await removeWork(work);
    await fs.mkdir(work, { recursive: true });
    
    const filePaths = ["output.txt"];
    const dirPaths = ["docs"];

    for (const p of dirPaths) {
        try {
            await fs.mkdir(path.join(work, p));
            console.log(`${p} successfully created`);
        } catch (err: any) {
            if (err.code === 'EEXIST') {
                console.log(`${p} already exists`);
            }
        }
    }

    for (const p of filePaths) {
        try {
            await fs.writeFile(path.join(work, p), '', { flag: 'wx' });
            console.log(`${p} successfully created`);
        } catch (err: any) {
            if (err.code === 'EEXIST') {
                console.log(`${p} already exists`);
            }
        }
    }    

    console.log("Filesystem root skipped (D82): creating files there needs administrator rights");
    await removeWork(work);
}

main();
