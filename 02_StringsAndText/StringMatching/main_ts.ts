// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.ts
// Changed: booleans print as True/False to match the shared output.
const s1: string = "abracadabra";
const s2: string = "abra";

console.log(`${s1} begins with ${s2}: ${s1.startsWith(s2) ? "True" : "False"}`);
console.log(`${s1} ends with ${s2}: ${s1.endsWith(s2) ? "True" : "False"}`);

if (s1.includes(s2)) {
  const indices: number[] = [];
  let pos = s1.indexOf(s2);
  
  // Find all occurrences
  while (pos !== -1) {
    indices.push(pos);
    pos = s1.indexOf(s2, pos + 1);
  }
  
  console.log(`${s1} contains ${s2} at these indices: ${indices.join(", ")}`);
} else {
  console.log(`${s1} does not contain ${s2}.`);
}