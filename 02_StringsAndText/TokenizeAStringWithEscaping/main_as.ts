// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Transliterated from main_rs.rs (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const SEPARATOR: string = "|";
const ESCAPE: string = "^";
const STRING: string = "one^|uno||three^^^^|four^^^|^cuatro|";

function tokenize(s: string): Array<string> {
  const tokens = new Array<string>();
  let token = "";
  let i = 0;
  while (i < s.length) {
    const ch = s.charAt(i);
    i++;
    if (ch == SEPARATOR) {
      tokens.push(token);
      token = "";
    } else if (ch == ESCAPE) {
      if (i < s.length) {
        token += s.charAt(i);
        i++;
      }
    } else {
      token += ch;
    }
  }
  tokens.push(token);
  return tokens;
}

const tokens = tokenize(STRING);
let out = "[";
for (let i = 0; i < tokens.length; i++) {
  if (i > 0) out += ", ";
  out += "'" + tokens[i] + "'";
}
console.log(out + "]");
