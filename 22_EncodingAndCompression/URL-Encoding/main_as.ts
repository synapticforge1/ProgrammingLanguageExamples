// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function encode(s: string): string {
  const hex = "0123456789ABCDEF";
  let out = "";
  const bytes = Uint8Array.wrap(String.UTF8.encode(s));
  for (let i = 0; i < bytes.length; i++) {
    const c: i32 = bytes[i];
    const alnum = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
    if (alnum) {
      out += String.fromCharCode(c);
    } else {
      out += "%" + hex.charAt(c >> 4) + hex.charAt(c & 15);
    }
  }
  return out;
}

console.log(encode("http://foo bar/"));
console.log(encode("Hello, World! ~-._*'()+ é€"));
