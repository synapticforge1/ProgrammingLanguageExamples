#! deno run
// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D76): it now measures sizes instead of assuming them: a number is a Float64 (BYTES_PER_ELEMENT), a string is its UTF-8 byte length, and the sized variables are typed arrays (Int8Array, Uint8Array, Float32Array; a complex number is a pair of floats) measured with byteLength.
(function main(): void {
    let i: number = 5;
    let r: string = '5';
    let f: number = 5.0;
    let c: Float64Array = new Float64Array([0, 5.0]);
    console.log(`i: ${sizeof(i)} bytes`);
    console.log(`r: ${sizeof(r)} bytes`);
    console.log(`f: ${sizeof(f)} bytes`);
    console.log(`c: ${sizeof(c)} bytes`);
    let iMin: Int8Array = new Int8Array([5]);
    let rMin: Uint8Array = new Uint8Array(['5'.charCodeAt(0)]);
    let fMin: Float32Array = new Float32Array([5.0]);
    let cMin: Float32Array = new Float32Array([0, 5.0]);
    console.log(`iMin: ${sizeof(iMin)} bytes`);
    console.log(`rMin: ${sizeof(rMin)} bytes`);
    console.log(`fMin: ${sizeof(fMin)} bytes`);
    console.log(`cMin: ${sizeof(cMin)} bytes`);
}).call(this)

function sizeof(value: number | string | ArrayBufferView): number {
    if (typeof value === 'number') {
        return Float64Array.BYTES_PER_ELEMENT; // a number is a 64-bit float
    } else if (typeof value === 'string') {
        return new TextEncoder().encode(value).length; // UTF-8 bytes
    } else {
        return value.byteLength; // a typed array
    }
}
