// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints no temporary path (it differs between machines), so the output is three fixed lines; the named file is also written and read back.
// 1. Unnamed File
// @ts-ignore
const invisiblePath = Deno.makeTempFileSync();
// @ts-ignore
const invisibleFile = Deno.openSync(invisiblePath, { read: true, write: true });

// 2. Named File
// @ts-ignore
const visiblePath = Deno.makeTempFileSync();
// @ts-ignore
console.log(`Temporary file created exclusively - Exists: ${!!Deno.statSync(visiblePath)}`);

// @ts-ignore
Deno.writeTextFileSync(visiblePath, "Hello, temporary file");
// @ts-ignore
console.log(`Wrote and read back: ${Deno.readTextFileSync(visiblePath)}`);

// Cleanup
invisibleFile.close();
// @ts-ignore
Deno.removeSync(invisiblePath);
// @ts-ignore
Deno.removeSync(visiblePath);

let exists = true;
try {
    // @ts-ignore
    Deno.statSync(visiblePath);
} catch (e) {
    exists = false;
}
console.log(`Cleanup Check - Exists: ${exists}`);
