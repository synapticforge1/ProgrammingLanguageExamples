// @ts-ignore
import * as fs from 'node:fs';
// @ts-ignore
import * as path from 'node:path';
// @ts-ignore
import process from 'node:process';

function main(): void {
    // In ES Modules, __dirname isn't available by default. 
    // This approach works for most modern TS environments:
    const cwd = process.cwd(); 

    const renameMap: Record<string, string> = {
        "docs/input.txt": "docs/output.txt",
        "docs": "mydocs"
    };

    for (const [oldName, newName] of Object.entries(renameMap)) {
        const oldPath = path.join(cwd, oldName);
        const newPath = path.join(cwd, newName);

        if (fs.existsSync(oldPath)) {
            try {
                fs.renameSync(oldPath, newPath);
                console.log(`Success: ${oldName} -> ${newName}`);
            } catch (err) {
                console.error(`Failed to rename ${oldName}:`, err);
            }
        } else {
            console.log(`Skipping: ${oldName} not found in ${cwd}`);
        }
    }
}

main();