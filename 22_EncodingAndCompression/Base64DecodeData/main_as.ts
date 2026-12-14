// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function findIndex(val: i32): i32 {
  if (val >= 65 && val <= 90) return val - 65; // 'A'..'Z'
  if (val >= 97 && val <= 122) return val - 97 + 26; // 'a'..'z'
  if (val >= 48 && val <= 57) return val - 48 + 52; // '0'..'9'
  if (val == 43) return 62; // '+'
  if (val == 47) return 63; // '/'
  return -1;
}

function decode(source: string): string {
  const length = source.length;
  const sink = new ArrayBuffer(length);
  const base = changetype<usize>(sink);
  let n: i32 = 0;
  for (let i = 0; i + 3 < length; i += 4) {
    const b3 = source.charCodeAt(i + 2); // might be the first padding byte
    const b4 = source.charCodeAt(i + 3); // might be the first or second padding byte
    const i1 = findIndex(source.charCodeAt(i));
    const i2 = findIndex(source.charCodeAt(i + 1));

    store<u8>(base + n, ((i1 << 2) | (i2 >> 4)) as u8); // first byte
    n++;
    if (b3 != 61) {
      const i3 = findIndex(b3);
      store<u8>(base + n, (((i2 & 0xf) << 4) | (i3 >> 2)) as u8); // second byte
      n++;
      if (b4 != 61) {
        const i4 = findIndex(b4);
        store<u8>(base + n, (((i3 & 0x3) << 6) | i4) as u8); // third byte
        n++;
      }
    }
  }
  return String.UTF8.decodeUnsafe(base, n);
}

const data: string = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=";
console.log(decode(data));
