// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const ruleCh: string[] = ["a", "a", "a", "a", "b", "r"];
const ruleN: i32[] = [1, 2, 4, 5, 1, 2];
const ruleRep: string[] = ["A", "B", "C", "D", "E", "F"];

function trString(oldString: string): string {
  const seen = new Map<string, i32>();
  let newChars = "";
  for (let k = 0; k < oldString.length; k++) {
    const c = oldString.charAt(k);
    const i = (seen.has(c) ? seen.get(c) : 0) + 1;
    seen.set(c, i);
    let r = c;
    for (let j = 0; j < ruleCh.length; j++) {
      if (ruleCh[j] == c && ruleN[j] == i) r = ruleRep[j];
    }
    newChars += r;
  }
  return newChars;
}

console.log("abracadabra -> " + trString("abracadabra"));
