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

    // title on "foo's bar"
    const title2 = "foo's bar".split(' ').map(word => {
        return word.charAt(0).toUpperCase() + word.slice(1).toLowerCase();
    }).join(' ');
    console.log(title2); // => "Foo's Bar" (handles apostrophe as part of word)

    // capwords same
    console.log(title2); // => "Foo's Bar"
}

main();