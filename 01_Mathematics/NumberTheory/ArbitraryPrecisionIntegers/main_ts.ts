// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main() {
    // Compute innermost exponent: 3^2 = 9
    const exp1 = 3n ** 2n;
    // Compute middle exponent: 4^(3^2) = 4^9
    const exp2 = 4n ** exp1;
    // Compute final result: 5^(4^(3^2)) = 5^exp2
    const y = 5n ** exp2;
    const yStr = y.toString();
    const len = yStr.length;
    const first20 = len > 20 ? yStr.substring(0, 20) : yStr;
    const last20 = len > 20 ? yStr.substring(len - 20) : yStr;
    console.log(`5**4**3**2 = ${first20}...${last20} and has ${len} digits`);
})();
