// Update your imports like this:
// @ts-ignore
import * as fs from 'node:fs/promises';
// @ts-ignore
import * as path from 'node:path';
// @ts-ignore
import process from 'node:process';

async function main() {
    // __dirname isn't available in all ESM environments (like Deno or pure Node ESM)
    // Here is a more robust way to get the current directory:
    const cwd = process.cwd(); 
    
    const filePaths = [path.join(cwd, "docs_ts", "output_ts.txt")];
    const dirPaths = [path.join(cwd, "docs_ts")];

    for (const p of dirPaths) {
        try {
            await fs.mkdir(p);
            console.log(`${p} successfully created`);
        } catch (err: any) {
            if (err.code === 'EEXIST') {
                console.log(`${p} already exists`);
            }
        }
    }

    for (const p of filePaths) {
        try {
            await fs.writeFile(p, '', { flag: 'wx' });
            console.log(`${p} successfully created`);
        } catch (err: any) {
            if (err.code === 'EEXIST') {
                console.log(`${p} already exists`);
            }
        }
    }    
}

main();