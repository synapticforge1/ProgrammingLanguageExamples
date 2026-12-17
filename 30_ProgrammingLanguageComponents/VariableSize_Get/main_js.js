// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// JavaScript has no sizeof: the closest honest means is a typed array, whose elements have a fixed byte size
// (BYTES_PER_ELEMENT) and whose byteLength is the size of its data.
const argslist = [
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
