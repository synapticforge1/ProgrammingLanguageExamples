// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// TypeScript has no sizeof: the closest honest means is a typed array, whose elements have a fixed byte size
// (BYTES_PER_ELEMENT) and whose byteLength is the size of its data (main_py's array module does the same).
const argslist: [string, ArrayLike<number>, { BYTES_PER_ELEMENT: number; new (a: ArrayLike<number>): { byteLength: number; length: number } }][] = [
  ["Int32Array", [], Int32Array],
  ["Uint8Array (hello world)", Array.from(new TextEncoder().encode("hello world")), Uint8Array],
  ["Uint16Array (hello \u2641)", Array.from("hello \u2641", (c) => c.charCodeAt(0)), Uint16Array],
  ["Int32Array", [1, 2, 3, 4, 5], Int32Array],
  ["Float64Array", [1.0, 2.0, 3.14], Float64Array],
];
for (const [name, init, ctor] of argslist) {
  const a = new ctor(init);
  console.log(`${name} length = ${a.length} \tSize = ${a.byteLength} (element ${ctor.BYTES_PER_ELEMENT} bytes)`);
}
