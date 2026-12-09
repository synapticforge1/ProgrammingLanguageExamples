// main.ts
const u: string = "abcdé";

// .at(-1) retrieves the last character string
// .codePointAt(0) gets the Unicode value of that character
const codePoint = u.at(-1)?.codePointAt(0);

console.log(codePoint);