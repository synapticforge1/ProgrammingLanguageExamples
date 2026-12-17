// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The whole of stdin is read once (a readline interface per question loses piped lines).
const fs = require('fs');

const lines = fs.readFileSync(0, 'utf8').split('\n');

process.stdout.write("Enter a Number: ");
const val = parseInt(lines[0].trim());
if (isNaN(val)) {
    process.stdout.write("Error: Please enter a valid integer for the number.\n");
} else {
    process.stdout.write("Enter a String: ");
    const str = (lines[1] || "").replace(/\r$/, "");
    process.stdout.write(`\n--- Results ---\nYour input:\n ${val} ${str}\n`);
}
