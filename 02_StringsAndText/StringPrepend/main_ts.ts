// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function main(): void {
    let s: string = "12345678";
    s = "0" + s; // by concatenation
    console.log(s);
}

main();
