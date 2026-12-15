// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function removeComments(line: string, sep: string): string {
  for (let k = 0; k < sep.length; k++) {
    const i = line.indexOf(sep.charAt(k));
    if (i >= 0) {
      line = line.substring(0, i);
    }
  }
  return line.trim();
}

console.log(removeComments("apples ; pears # and bananas", ";#"));
console.log(removeComments("apples ; pears # and bananas", "!"));
