// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints no temporary path (it differs between machines), so the output is three fixed lines; the named file is also written and read back.
// Changed (D92): Node's standard library replaces Deno's.
import { closeSync, mkdtempSync, openSync, readFileSync, rmSync, rmdirSync, statSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

// 1. Unnamed File
// a new private folder for each run, and the "x" flag: the file must not exist yet
const folder = mkdtempSync(join(tmpdir(), "secure-"));
const invisiblePath = join(folder, "unnamed.tmp");
const invisibleFile = openSync(invisiblePath, "wx+", 0o600);

// 2. Named File
const visiblePath = join(folder, "named.tmp");
closeSync(openSync(visiblePath, "wx", 0o600));
console.log(`Temporary file created exclusively - Exists: ${!!statSync(visiblePath)}`);

writeFileSync(visiblePath, "Hello, temporary file");
console.log(`Wrote and read back: ${readFileSync(visiblePath, "utf8")}`);

// Cleanup
closeSync(invisibleFile);
rmSync(invisiblePath);
rmSync(visiblePath);
rmdirSync(folder);

let exists = true;
try {
    statSync(visiblePath);
} catch (e) {
    exists = false;
}
console.log(`Cleanup Check - Exists: ${exists}`);
