// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sumDigits(num: number, base: number = 10): number | void {
        if (base < 2) {
            console.error("Error: base must be at least 2");
            return;
        }
        
        let absNum: number = Math.abs(num);
        let sum: number = 0;
        
        while (absNum >= base) {
            const rem: number = absNum % base;
            absNum = Math.floor(absNum / base);
            sum += rem;
        }
        
        return sum + absNum;
    }

(function main(){
    console.log(sumDigits(1));
    console.log(sumDigits(12345));
    console.log(sumDigits(-123045));
    console.log(sumDigits(0xfe, 16));
    console.log(sumDigits(0xf0e, 16));
})()