// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.ts

/**
 * Encodes a Unicode code point to UTF-8 bytes using the Standard Web API
 */
function utf8Encode(codePoint: number): Uint8Array {
  const char = String.fromCodePoint(codePoint);
  return new TextEncoder().encode(char);
}

/**
 * Decodes UTF-8 bytes back to a Unicode code point using the Standard Web API
 */
function utf8Decode(bytes: Uint8Array): number {
  const decodedString = new TextDecoder().decode(bytes);
  return decodedString.codePointAt(0) || 0;
}

/**
 * Hardcoded lookup for Unicode Names since they aren't in the JS standard library
 * and the standard module that is available for Node.js cannot be used here.
 */
const UNICODE_NAMES: Record<number, string> = {
  0x0041: "LATIN CAPITAL LETTER A",
  0x00F6: "LATIN SMALL LETTER O WITH DIAERESIS",
  0x0416: "CYRILLIC CAPITAL LETTER ZHE",
  0x20AC: "EURO SIGN",
  0x1D11E: "MUSICAL SYMBOL G CLEF",
};

function encodeDecode() {
  const codePoints = [0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E];

  console.log("Char  Name                                 Unicode  UTF-8         Decoded");

  for (const cp of codePoints) {
    const char = String.fromCodePoint(cp);
    const name = UNICODE_NAMES[cp] || "";
    const unicodeHex = `U+${cp.toString(16).toUpperCase().padStart(5, "0")}`;

    const bytes = utf8Encode(cp);
    const utf8Hex = Array.from(bytes)
      .map((b) => b.toString(16).toUpperCase().padStart(2, "0"))
      .join(" ");

    const decodedCp = utf8Decode(bytes);
    const decodedChar = String.fromCodePoint(decodedCp);

    // Padding logic: n = 4 if <= 0xFFFF else 5
    const n = cp <= 0xFFFF ? 4 : 5;
    // Padding logic: m = 12 if decoded <= 0xFFFF else 11
    const m = decodedCp <= 0xFFFF ? 12 : 11;

    console.log(
      `${char.padEnd(n + char.length - 1)}  ${name.padEnd(35)}  ${unicodeHex}  ${utf8Hex.padEnd(m)}  ${decodedChar}`
    );
  }
}

encodeDecode();