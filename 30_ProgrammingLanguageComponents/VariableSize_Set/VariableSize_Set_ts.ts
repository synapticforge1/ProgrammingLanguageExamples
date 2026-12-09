#! deno run
type Complex = { real: number; imag: number };

(function main(): void {
    let i: number = 5;
    let r: string = '5';
    let f: number = 5.0;
    let c: Complex = { real: 0, imag: 5.0 };
    console.log(`i: ${sizeof(i)} bytes`);
    console.log(`r: ${sizeof(r)} bytes`);
    console.log(`f: ${sizeof(f)} bytes`);
    console.log(`c: ${sizeofComplex(c)} bytes`);
    let iMin: number = 5;
    let rMin: string = '5';
    let fMin: number = 5.0;
    let cMin: Complex = { real: 0, imag: 5.0 };
    console.log(`iMin: ${sizeof(iMin)} bytes`);
    console.log(`rMin: ${sizeof(rMin)} bytes`);
    console.log(`fMin: ${sizeof(fMin)} bytes`);
    console.log(`cMin: ${sizeofComplex(cMin)} bytes`);
}).call(this)

function sizeof(value: any): number {
    if (typeof value === 'number') {
        return 8; // Assuming 64-bit floating point for numbers
    } else if (typeof value === 'string') {
        return value.length * 2; // Assuming 2 bytes per character (UTF-16)
    } else {
        return 0; // Default case, not accurate for all types
    }
}

function sizeofComplex(c: Complex): number {
    return 16; // Assuming 8 bytes for each part of the complex number (real and imaginary)
}