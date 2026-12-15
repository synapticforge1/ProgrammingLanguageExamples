// Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function main(): void {
    const original: string = "Mary had a %s lamb.";
    const extra: string = "little";
    console.log(original.replace("%s", extra));
    // Output: Mary had a little lamb.
}
main();
