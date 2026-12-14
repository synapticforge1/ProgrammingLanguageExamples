// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main(){
        console.log(['abc', 'ABC', '123'].map((_, i) => 
                ['abc', 'ABC', '123'].map(str => str[i]).join('')
        ).join('\n'));
})();
    