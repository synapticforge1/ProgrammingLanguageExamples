// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_ts.ts.
function runner() {
    const arr = new Array(1000000);
    for (let i = 1; i <= 1000000; i++) {
        // Pre-filling the array is much faster than string addition
        arr[i - 1] = i.toString();
    }
    return arr.join(' ') + ' ';
}

const start = performance.now();
const output = runner();
const end = performance.now();

// The string itself is not printed (about 6.9 MB); a summary read back from it is.
const numbers = output.trimEnd().split(' ');
console.log(`Built a string of ${numbers.length} numbers: ${output.length} characters`);
console.log(`Last number: ${numbers[numbers.length - 1]}`);

console.error(`${end - start} milli-s`);
