// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function tokenize(s: string, esc: string, sep: string): string[] {
  const a: string[] = [];
  let t = "";
  for (let i = 0; i < s.length; i += 1) {
    const c = s.charAt(i);
    if (c === esc) t += s.charAt(++i);
    else if (c !== sep) t += c;
    else {
      a.push(t);
      t = "";
    }
  }
  a.push(t);
  return a;
}

const s = "one^|uno||three^^^^|four^^^|^cuatro|";
const a = tokenize(s, "^", "|");
console.log("[" + a.map((t) => "'" + t + "'").join(", ") + "]");
