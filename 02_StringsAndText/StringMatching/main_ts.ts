// main.ts
const s1: string = "abracadabra";
const s2: string = "abra";

console.log(`${s1} begins with ${s2}: ${s1.startsWith(s2)}`);
console.log(`${s1} ends with ${s2}: ${s1.endsWith(s2)}`);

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