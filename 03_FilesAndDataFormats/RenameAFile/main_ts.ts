// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_ts/ copy of docs/ (removed at the end) so the folder stays unchanged, prints relative names, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
// @ts-ignore
import * as fs from 'node:fs';
// @ts-ignore
import * as path from 'node:path';
// @ts-ignore
import process from 'node:process';

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
function removeWork(work: string): void {
    for (let attempt = 0; attempt < 50; attempt++) {
        try { fs.rmSync(work, { recursive: true, force: true }); } catch (err) { }
        if (!fs.existsSync(work)) return;
        // @ts-ignore
        Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 20);
    }
    throw new Error(`cannot remove ${work}`);
}

function main(): void {
    // In ES Modules, __dirname isn't available by default. 
    // This approach works for most modern TS environments:
    const cwd = process.cwd(); 
    const work = path.join(cwd, "work_ts");
    removeWork(work);
    fs.mkdirSync(path.join(work, "docs"), { recursive: true });
    fs.copyFileSync(path.join(cwd, "docs", "input.txt"), path.join(work, "docs", "input.txt"));

    const renameMap: Record<string, string> = {
        "docs/input.txt": "docs/output.txt",
        "docs": "mydocs"
    };

    for (const [oldName, newName] of Object.entries(renameMap)) {
        const oldPath = path.join(work, oldName);
        const newPath = path.join(work, newName);

        if (fs.existsSync(oldPath)) {
            try {
                for (let attempt = 0; ; attempt++) {
                    try {
                        fs.renameSync(oldPath, newPath);
                        break;
                    } catch (err) {
                        if (attempt >= 99) throw err;
                        // @ts-ignore
                        Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 20);
                    }
                }
                console.log(`Renamed ${oldName} to ${newName}`);
            } catch (err) {
                console.error(`Failed to rename ${oldName}:`, err);
            }
        } else {
            console.log(`Skipping: ${oldName} not found`);
        }
    }

    console.log(`mydocs/output.txt exists: ${fs.existsSync(path.join(work, "mydocs", "output.txt"))}`);
    removeWork(work);
    console.log("Filesystem root: skipped (needs administrator rights)");
}

main();
