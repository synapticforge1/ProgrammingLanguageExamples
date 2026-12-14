// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main() {
    const myDict: { [key: string]: number } = {
        hello: 13,
        world: 31,
        '!': 71
    };

    // Iterating over key-value pairs
    for (const [key, value] of Object.entries(myDict)) {
        console.log(`key = ${key}, value = ${value}`);
    }

    // Iterating over keys
    for (const key in myDict) {
        console.log(`key = ${key}`);
    }
    // (the same, with Object.keys)
    for (const key of Object.keys(myDict)) {
        console.log(`key = ${key}`);
    }

    // Iterating over values
    for (const value of Object.values(myDict)) {
        console.log(`value = ${value}`);
    }
})();