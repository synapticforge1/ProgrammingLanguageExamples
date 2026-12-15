// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function stripChars(s: string, r: string): string {
    return s.split('').filter(c => !r.includes(c)).join('');
}

console.log(stripChars('She was a soul stripper. She took my heart!', 'aei')); // Output: "Sh ws  soul strppr. Sh took my hrt!"
