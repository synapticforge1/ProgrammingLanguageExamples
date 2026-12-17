// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// JavaScript variables have no chosen size: typed arrays are the way to pick one, and BYTES_PER_ELEMENT gives it.
// A complex number is two floats.
console.log("i: " + Float64Array.BYTES_PER_ELEMENT + " bytes"); // a Number is a double
console.log("r: " + Uint16Array.BYTES_PER_ELEMENT + " bytes"); // a UTF-16 code unit
console.log("f: " + Float64Array.BYTES_PER_ELEMENT + " bytes");
console.log("c: " + 2 * Float64Array.BYTES_PER_ELEMENT + " bytes");
console.log("iMin: " + Int8Array.BYTES_PER_ELEMENT + " bytes");
console.log("rMin: " + Uint8Array.BYTES_PER_ELEMENT + " bytes");
console.log("fMin: " + Float32Array.BYTES_PER_ELEMENT + " bytes");
console.log("cMin: " + 2 * Float32Array.BYTES_PER_ELEMENT + " bytes");
