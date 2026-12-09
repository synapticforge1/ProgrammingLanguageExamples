// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const numbers = [2, 4, 3, 1, 2];
console.log(numbers.join(" "));
numbers.sort((a, b) => a - b);
console.log(numbers.join(" "));
