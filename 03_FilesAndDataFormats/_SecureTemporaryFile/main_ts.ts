// 1. Unnamed File
// @ts-ignore
const invisiblePath = Deno.makeTempFileSync();
// @ts-ignore
const invisibleFile = Deno.openSync(invisiblePath, { read: true, write: true });
// @ts-ignore
console.log(`<fdopen> - Exists: ${!!Deno.statSync(invisiblePath)}`);

// 2. Named File
// @ts-ignore
const visiblePath = Deno.makeTempFileSync();
// @ts-ignore
console.log(`${visiblePath} - Exists: ${!!Deno.statSync(visiblePath)}`);

// Cleanup
invisibleFile.close();
// @ts-ignore
Deno.removeSync(invisiblePath);
// @ts-ignore
Deno.removeSync(visiblePath);

try {
    // @ts-ignore
    Deno.statSync(visiblePath);
} catch (e) {
    console.log("Cleanup Check - Visible file successfully removed");
}