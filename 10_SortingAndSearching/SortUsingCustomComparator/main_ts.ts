// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const strings: string[] = ["Here", "are", "some", "sample", "strings", "to", "be", "sorted"];

// descending length, then ascending case-insensitive order
strings.sort((l, r) => {
  if (l.length !== r.length) return r.length - l.length;
  const a = l.toLowerCase(), b = r.toLowerCase();
  return a < b ? -1 : a > b ? 1 : 0;
});
console.log(strings.join(" "));
