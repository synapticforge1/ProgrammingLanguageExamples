// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function compress(uncompressed: string): number[] {
        // Build the dictionary.
        let dictSize = 256;
        const dictionary: { [key: string]: number } = {};
        for (let i = 0; i < dictSize; i++) {
            dictionary[String.fromCharCode(i)] = i;
        }
    
        let w = "";
        const result: number[] = [];
        for (const c of uncompressed) {
            const wc = w + c;
            if (wc in dictionary) {
                w = wc;
            } else {
                result.push(dictionary[w]);
                // Add wc to the dictionary.
                dictionary[wc] = dictSize;
                dictSize++;
                w = c;
            }
        }
    
        // Output the code for w.
        if (w) {
            result.push(dictionary[w]);
        }
        return result;
}
    
function decompress(compressed: number[]): string {
        // Build the dictionary.
        let dictSize = 256;
        const dictionary: { [key: number]: string } = {};
        for (let i = 0; i < dictSize; i++) {
            dictionary[i] = String.fromCharCode(i);
        }
    
        let result = "";
        let w = String.fromCharCode(compressed.shift()!);
        result += w;
        for (const k of compressed) {
            let entry: string;
            if (k in dictionary) {
                entry = dictionary[k];
            } else if (k === dictSize) {
                entry = w + w[0];
            } else {
                throw new Error(`Bad compressed k: ${k}`);
            }
            result += entry;
    
            // Add w+entry[0] to the dictionary.
            dictionary[dictSize] = w + entry[0];
            dictSize++;
    
            w = entry;
        }
        return result;
}

(function main(){
    // How to use:
    const compressed = compress('TOBEORNOTTOBEORTOBEORNOT');
    console.log(`[${compressed.join(", ")}]`);
    const decompressed = decompress(compressed);
    console.log(decompressed);
    
})()  