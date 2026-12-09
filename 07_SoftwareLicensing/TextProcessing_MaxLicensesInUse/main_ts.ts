// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import * as fs from 'node:fs';
import * as path from 'node:path';
import process from 'node:process';

let outCount: number = 0;
let maxOut: number = -1;
let maxTimes: string[] = [];

const cwd: string = process.cwd();
const filePath: string = path.join(cwd, '/rsc/mlijobs.txt');

const jobs: string[] = fs.readFileSync(filePath, 'utf-8').split('\n').filter(Boolean);

jobs.forEach((job: string) => {
    outCount += job.includes('OUT') ? 1 : -1;
    if (outCount > maxOut) {
        maxOut = outCount;
        maxTimes = [];
    }
    if (outCount === maxOut) {
        const parts: string[] = job.split(/\s+/);
        if (parts.length > 3) {
            maxTimes.push(parts[3]);
        }
    }
});

console.log(`Maximum simultaneous license use is ${maxOut} at the following times:`);
console.log('  ' + maxTimes.join('\n  '));
