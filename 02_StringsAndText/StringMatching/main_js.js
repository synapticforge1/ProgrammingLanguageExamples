// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const stringA = "abracadabra", stringB = "abra";
const matches = [];
let m;

// stringA starts with stringB
const q1 = stringA.substring(0, stringB.length) == stringB;

// stringA contains stringB
const q2 = stringA.indexOf(stringB);

// multiple matches
const q2multi = new RegExp(stringB, 'g');
while ((m = q2multi.exec(stringA))) {
  matches.push(m.index);
}

// stringA ends with stringB
const q3 = stringA.substr(-stringB.length) == stringB;

const tf = (b) => (b ? "True" : "False");
console.log(`${stringA} begins with ${stringB}: ${tf(q1)}`);
console.log(`${stringA} ends with ${stringB}: ${tf(q3)}`);
if (q2 !== -1) {
  console.log(`${stringA} contains ${stringB} at these indices: ${matches.join(", ")}`);
} else {
  console.log(`${stringA} does not contain ${stringB}.`);
}
