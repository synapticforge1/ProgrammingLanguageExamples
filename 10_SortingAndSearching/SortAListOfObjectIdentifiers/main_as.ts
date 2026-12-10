// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const data: string[] = [
  "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
  "1.3.6.1.4.1.11.2.17.5.2.0.79",
  "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
  "1.3.6.1.4.1.11150.3.4.0.1",
  "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
  "1.3.6.1.4.1.11150.3.4.0",
];

function parts(s: string): i64[] {
  const out: i64[] = [];
  const fields = s.split(".");
  for (let i = 0; i < fields.length; i++) {
    out.push(I64.parseInt(fields[i]));
  }
  return out;
}

// Missing segments count as smaller
function compare(a: string, b: string): i32 {
  const pa = parts(a);
  const pb = parts(b);
  const length = max(pa.length, pb.length);
  for (let i = 0; i < length; i++) {
    const va: i64 = i < pa.length ? pa[i] : -1;
    const vb: i64 = i < pb.length ? pb[i] : -1;
    if (va != vb) return va < vb ? -1 : 1;
  }
  return 0;
}

data.sort(compare);

for (let i = 0; i < data.length; i++) {
  console.log(data[i]);
}
