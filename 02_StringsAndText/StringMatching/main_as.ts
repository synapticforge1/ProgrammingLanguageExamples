// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function tf(b: boolean): string {
  return b ? "True" : "False";
}

function main(): void {
  const s1: string = "abracadabra";
  const s2: string = "abra";

  console.log(s1 + " begins with " + s2 + ": " + tf(s1.startsWith(s2)));
  console.log(s1 + " ends with " + s2 + ": " + tf(s1.endsWith(s2)));

  if (s1.includes(s2)) {
    let out: string = "";
    let pos: i32 = s1.indexOf(s2);

    // Find all occurrences
    while (pos != -1) {
      if (out.length > 0) out += ", ";
      out += pos.toString();
      pos = s1.indexOf(s2, pos + 1);
    }

    console.log(s1 + " contains " + s2 + " at these indices: " + out);
  } else {
    console.log(s1 + " does not contain " + s2 + ".");
  }
}

main();
