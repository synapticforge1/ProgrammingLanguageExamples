// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Strings are UTF-16 here, so the encoder and decoder work on the code point arithmetic directly.

// Encodes a Unicode code point to UTF-8 bytes.
function utf8Encode(cp: i32): Array<i32> {
  const b = new Array<i32>();
  if (cp < 0x80) {
    b.push(cp);
  } else if (cp < 0x800) {
    b.push(0xC0 | (cp >> 6));
    b.push(0x80 | (cp & 0x3F));
  } else if (cp < 0x10000) {
    b.push(0xE0 | (cp >> 12));
    b.push(0x80 | ((cp >> 6) & 0x3F));
    b.push(0x80 | (cp & 0x3F));
  } else {
    b.push(0xF0 | (cp >> 18));
    b.push(0x80 | ((cp >> 12) & 0x3F));
    b.push(0x80 | ((cp >> 6) & 0x3F));
    b.push(0x80 | (cp & 0x3F));
  }
  return b;
}

// Decodes UTF-8 bytes back to a Unicode code point.
function utf8Decode(b: Array<i32>): i32 {
  const b0 = b[0];
  if (b0 < 0x80) return b0;
  if (b0 < 0xE0) return ((b0 & 0x1F) << 6) | (b[1] & 0x3F);
  if (b0 < 0xF0) return ((b0 & 0x0F) << 12) | ((b[1] & 0x3F) << 6) | (b[2] & 0x3F);
  return ((b0 & 0x07) << 18) | ((b[1] & 0x3F) << 12) | ((b[2] & 0x3F) << 6) | (b[3] & 0x3F);
}

// AssemblyScript has no Unicode character names.
function nameOf(cp: i32): string {
  if (cp == 0x0041) return "LATIN CAPITAL LETTER A";
  if (cp == 0x00F6) return "LATIN SMALL LETTER O WITH DIAERESIS";
  if (cp == 0x0416) return "CYRILLIC CAPITAL LETTER ZHE";
  if (cp == 0x20AC) return "EURO SIGN";
  if (cp == 0x1D11E) return "MUSICAL SYMBOL G CLEF";
  return "";
}

function hex(v: i32, width: i32): string {
  return v.toString(16).toUpperCase().padStart(width, "0");
}

const codePoints: Array<i32> = [0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E];
console.log("Char  Name                                 Unicode  UTF-8         Decoded");
for (let i = 0; i < codePoints.length; i++) {
  const cp = codePoints[i];
  const bytes = utf8Encode(cp);
  const decoded = utf8Decode(bytes);
  let utf8Hex = "";
  for (let j = 0; j < bytes.length; j++) {
    if (j > 0) utf8Hex += " ";
    utf8Hex += hex(bytes[j], 2);
  }
  const n = cp <= 0xFFFF ? 4 : 5;
  const m = decoded <= 0xFFFF ? 12 : 11;
  console.log(
    String.fromCodePoint(cp) + " ".repeat(n - 1) + "  " + nameOf(cp).padEnd(35) +
    "  U+" + hex(cp, 5) + "  " + utf8Hex.padEnd(m) + "  " + String.fromCodePoint(decoded)
  );
}
