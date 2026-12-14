// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function m2f_e(s: string, st: string[]): number[] {
        return s.split('').map(ch => {
            const index = st.indexOf(ch);
            st.unshift(st.splice(index, 1)[0]);
            return index;
        });
    }
    
    function m2f_d(sq: number[], st: string[]): string {
        return sq.map(i => {
            const ch = st[i];
            st.unshift(st.splice(i, 1)[0]);
            return ch;
        }).join('');
    }
    
(function main(){
    const ST = 'abcdefghijklmnopqrstuvwxyz'.split('');
    const testStrings = ['broood', 'bananaaa', 'hiphophiphop'];
    
    testStrings.forEach(s => {
        const encode = m2f_e(s, [...ST]);
        console.log(`${("'" + s + "'").padStart(14)} encodes to [${encode.join(', ')}], decodes back to '${m2f_d(encode, [...ST])}'`);
        console.assert(s === m2f_d(encode, [...ST]), 'Whoops!');
    });
}).call(this)