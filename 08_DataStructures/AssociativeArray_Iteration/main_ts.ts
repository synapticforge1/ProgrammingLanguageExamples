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

    // Iterating over values
    for (const value of Object.values(myDict)) {
        console.log(`value = ${value}`);
    }
})();