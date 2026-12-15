// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function isAlpha(c: i32): bool {
  return (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
}

function up(c: i32): i32 {
  return c >= 97 && c <= 122 ? c - 32 : c;
}

function low(c: i32): i32 {
  return c >= 65 && c <= 90 ? c + 32 : c;
}

function swapcase(s: string): string {
  let out = "";
  for (let i = 0; i < s.length; i++) {
    const c = s.charCodeAt(i);
    out += String.fromCharCode(c >= 65 && c <= 90 ? low(c) : up(c));
  }
  return out;
}

function capitalize(s: string): string {
  if (s.length == 0) return s;
  return s.charAt(0).toUpperCase() + s.substring(1).toLowerCase();
}

// like Python's str.title(): a letter after a non-letter starts a word
function title(s: string): string {
  let out = "";
  let prevAlpha = false;
  for (let i = 0; i < s.length; i++) {
    const c = s.charCodeAt(i);
    const a = isAlpha(c);
    out += String.fromCharCode(a ? (prevAlpha ? low(c) : up(c)) : c);
    prevAlpha = a;
  }
  return out;
}

// like Python's string.capwords(): capitalize each space-separated word
function capwords(s: string): string {
  const words = s.split(" ");
  let out = "";
  for (let i = 0; i < words.length; i++) {
    if (i > 0) out += " ";
    out += capitalize(words[i]);
  }
  return out;
}

const s: string = "alphaBETA";
console.log(s.toUpperCase());
console.log(s.toLowerCase());
console.log(swapcase(s));
console.log(capitalize("fOo bAR"));
console.log(title("fOo bAR"));
console.log(capwords("fOo bAR"));
console.log(title("foo's bar"));
console.log(capwords("foo's bar"));
