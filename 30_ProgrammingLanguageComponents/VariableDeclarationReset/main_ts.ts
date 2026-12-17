// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main() {
        const s: number[] = [1, 2, 2, 3, 4, 4, 5];
        
        let prev: number | undefined;
        
        for (let i = 0; i < s.length; i++) {
            const curr = s[i];
            if (i > 0 && curr === prev) {
                console.log(i);
            }
            prev = curr;
        }
})() 
