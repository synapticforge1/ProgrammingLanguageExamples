// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D48): prints the byte and character lengths of three strings (was: the byte length of "Hello, World!" only).
function main(): void {
    for (const s of ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"]) {
        const bytes: Uint8Array = new TextEncoder().encode(s);
        // [...s] iterates code points; s.length would count UTF-16 units.
        console.log(`${s}: ${bytes.length} bytes, ${[...s].length} characters`);
    }
    // Output: 13/13, 7/5, 28/7
}

main();
