// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the "foo's bar" title line follows Python's title() ("Foo'S Bar"), the reference output.
function main() {
    const s: string = "alphaBETA";
    console.log(s.toUpperCase()); // => "ALPHABETA"
    console.log(s.toLowerCase()); // => "alphabeta"

    // No direct swapcase, so manual
    const swapped = s.split('').map(char => {
        if (char === char.toLowerCase()) return char.toUpperCase();
        if (char === char.toUpperCase()) return char.toLowerCase();
        return char;
    }).join('');
    console.log(swapped); // => "ALPHAbeta"

    // Capitalize
    let str1 = "fOo bAR";
    if (str1.length > 0) {
        str1 = str1.charAt(0).toUpperCase() + str1.slice(1).toLowerCase();
    }
    console.log(str1); // => "Foo bar"

    // Title case
    const title = "fOo bAR".split(' ').map(word => {
        return word.charAt(0).toUpperCase() + word.slice(1).toLowerCase();
    }).join(' ');
    console.log(title); // => "Foo Bar"

    // capwords equivalent (same)
    console.log(title); // => "Foo Bar"

    // title on "foo's bar": like Python's str.title(), a letter after a non-letter starts a word
    const title2 = "foo's bar".replace(/[A-Za-z]+/g, w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase());
    console.log(title2); // => "Foo'S Bar"

    // capwords: split on spaces only, so the apostrophe stays inside the word
    const capwords2 = "foo's bar".split(' ').map(word => {
        return word.charAt(0).toUpperCase() + word.slice(1).toLowerCase();
    }).join(' ');
    console.log(capwords2); // => "Foo's Bar"
}

main();
