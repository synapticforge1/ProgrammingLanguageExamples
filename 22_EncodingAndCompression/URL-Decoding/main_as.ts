// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function hexval(c: i32): i32 {
  if (c >= 48 && c <= 57) return c - 48;
  if (c >= 97 && c <= 102) return c - 97 + 10;
  if (c >= 65 && c <= 70) return c - 65 + 10;
  return -1;
}

// Decodes the ASCII input into UTF-8 bytes, then to a string; returns "bad string" on a malformed escape.
function decode(s: string): string {
  const out = new Uint8Array(s.length);
  let n = 0;
  let i = 0;
  while (i < s.length) {
    let c = s.charCodeAt(i);
    if (c == 43) {
      c = 32;
    } else if (c == 37) {
      if (i + 2 >= s.length) return "bad string";
      const h = hexval(s.charCodeAt(i + 1));
      const l = hexval(s.charCodeAt(i + 2));
      if (h < 0 || l < 0) return "bad string";
      c = h * 16 + l;
      i += 2;
    }
    out[n++] = <u8>c;
    i++;
  }
  return String.UTF8.decode(out.buffer.slice(0, n));
}

const urls: string[] = ["http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"];
for (let k = 0; k < urls.length; k++) console.log(decode(urls[k]));
