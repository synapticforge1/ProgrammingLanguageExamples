// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): each value is printed rounded to 14 significant digits (g14, an exact tie going to the even digit), because the last digits depend on the platform's math library.
function radians(degrees: number): number {
    return degrees * (Math.PI / 180);
}

function degrees(radians: number): number {
    return radians * (180 / Math.PI);
}

// (toPrecision rounds a tie up, so a tie is found from the exact 40-digit expansion and truncated when the 14th digit is even)
function g14(x: number): string {
    const e = x.toExponential(39);
    const digits = e.slice(0, 1) + e.slice(2, 41);
    if (digits[14] === "5" && /^0*$/.test(digits.slice(15)) && Number(digits[13]) % 2 === 0) {
        return String(Number(digits[0] + "." + digits.slice(1, 14) + e.slice(41)));
    }
    return String(Number(x.toPrecision(14)));
}

(function main() {
    const rad: number = Math.PI / 4;
    const deg: number = 45.0;

    console.log("Sine:", g14(Math.sin(rad)), g14(Math.sin(radians(deg))));
    console.log("Cosine:", g14(Math.cos(rad)), g14(Math.cos(radians(deg))));
    console.log("Tangent:", g14(Math.tan(rad)), g14(Math.tan(radians(deg))));

    const arcsine: number = Math.asin(Math.sin(rad));
    console.log("Arcsine:", g14(arcsine), g14(degrees(arcsine)));

    const arccosine: number = Math.acos(Math.cos(rad));
    console.log("Arccosine:", g14(arccosine), g14(degrees(arccosine)));

    const arctangent: number = Math.atan(Math.tan(rad));
    console.log("Arctangent:", g14(arctangent), g14(degrees(arctangent)));
})()
