// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function m2fEncode(s: string): Array<i32> {
  const st = new Array<string>();
  const letters = "abcdefghijklmnopqrstuvwxyz";
  for (let i = 0; i < 26; i++) st.push(letters.charAt(i));
  const out = new Array<i32>();
  for (let k = 0; k < s.length; k++) {
    const ch = s.charAt(k);
    const index = st.indexOf(ch);
    st.splice(index, 1);
    st.unshift(ch);
    out.push(index);
  }
  return out;
}

function m2fDecode(sq: Array<i32>): string {
  const st = new Array<string>();
  const letters = "abcdefghijklmnopqrstuvwxyz";
  for (let i = 0; i < 26; i++) st.push(letters.charAt(i));
  let out = "";
  for (let k = 0; k < sq.length; k++) {
    const i = sq[k];
    const ch = st[i];
    st.splice(i, 1);
    st.unshift(ch);
    out += ch;
  }
  return out;
}

const testStrings: Array<string> = ["broood", "bananaaa", "hiphophiphop"];
for (let t = 0; t < testStrings.length; t++) {
  const s = testStrings[t];
  const encode = m2fEncode(s);
  const decoded = m2fDecode(encode);
  const quoted = "'" + s + "'";
  console.log(quoted.padStart(14) + " encodes to [" + encode.join(", ") + "], decodes back to '" + decoded + "'");
  assert(decoded == s, "Whoops!");
}
