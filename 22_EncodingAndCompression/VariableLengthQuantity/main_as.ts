// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function toSeq(x: u64): Array<u8> {
  let i = 9;
  for (; i > 0; i--) {
    if ((x & (<u64>127 << <u64>(i * 7))) != 0) break;
  }
  const out = new Array<u8>();
  for (let j = 0; j <= i; j++) {
    out.push(<u8>((x >> <u64>((i - j) * 7)) & 127) | 128);
  }
  out[i] ^= 128;
  return out;
}

function fromSeq(seq: Array<u8>): u64 {
  let r: u64 = 0;
  for (let k = 0; k < seq.length; k++) {
    const b = seq[k];
    r = (r << 7) | <u64>(b & 127);
    if ((b & 128) == 0) break;
  }
  return r;
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
function octetBits(b: u32): string {
  return (b & 255).toString(2).padStart(8, "0");
}

function binString(x: u64): string {
  let n = 1;
  while (n < 8 && (x >> <u64>(8 * n)) != 0) n++;
  let s = "";
  for (let i = n - 1; i >= 0; i--) {
    if (i != n - 1) s += "_";
    s += octetBits(<u32>((x >> <u64>(8 * i)) & 255));
  }
  return s;
}

// Most significant group first, continuation flag set on all but the first octet.
function vlqString(seq: Array<u8>): string {
  let s = "";
  for (let i = 0; i < seq.length; i++) {
    if (i > 0) s += "_";
    s += octetBits((<u32>seq[i] & 127) | (i > 0 ? 128 : 0));
  }
  return s;
}

const xs: Array<u64> = [254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff];
for (let k = 0; k < xs.length; k++) {
  const x = xs[k];
  const s = toSeq(x);
  console.log("int: " + x.toString().padStart(7, " ") + " bin: " + binString(x).padStart(26, " ") +
    " vlq: " + vlqString(s).padStart(35, " ") + " vlq->int: " + fromSeq(s).toString().padStart(7, " "));
}
