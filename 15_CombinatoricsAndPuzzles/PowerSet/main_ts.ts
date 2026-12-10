// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function powersetlist(s: number[]): number[][] {
        let r: number[][] = [[]];
        for (const e of s) {
            console.log(`r: ${JSON.stringify(r).replace(/,/g, ", ").padEnd(55)} e: ${e}`);
            r = r.concat(r.map(x => [...x, e]));
        }
        return r;
    }
    
    const s: number[] = [0, 1, 2, 3];
    console.log(`\npowersetlist(${JSON.stringify(s).replace(/,/g, ", ")}) =\n  ${JSON.stringify(powersetlist(s)).replace(/,/g, ", ")}`);
    
    