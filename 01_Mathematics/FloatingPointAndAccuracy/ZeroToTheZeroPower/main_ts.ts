// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): Decimal 0 ** 0 now prints <Exception raised> as the Python version does (decimal.js returns 1).
// @ts-ignore
import Decimal from "npm:decimal.js@10.6.0";

function zeroPowerZero(): void {
    // We use strings to represent these to ensure we can identify the 'intent'
    const inputs = [
        { val: 0, str: "0" },
        { val: 0.0, str: "0.0" },
        { val: new Decimal('0'), str: "0" },
        { val: 0, str: "0" },
        { val: -0.0, str: "-0.0" },
        { val: new Decimal('-0.0'), str: "-0.0" }
    ];

    for (const i of inputs) {
        for (const j of inputs) {
            let ans: string;
            try {
                if (typeof i.val === 'number') {
                    // Python: math.pow(float(i), float(j))
                    const result = Math.pow(i.val, Number(j.val));
                    ans = result.toFixed(1);
                } else if (i.val instanceof Decimal) {
                    // Python: i ** int(j)
                    const exponent = new Decimal(j.val.toString()).toNumber();
                    if (i.val.isZero() && exponent === 0) throw new Error("InvalidOperation"); // Python decimal: 0 ** 0 raises
                    const result = i.val.pow(exponent);
                    ans = result.toString();
                } else {
                    ans = "<Unsupported type>";
                }
            } catch (e) {
                ans = "<Exception raised>";
            }

            // Python format: f"{i:>5} ** {j:<5} {'=':<3} {ans}"
            const part1 = i.str.padStart(5);
            const part2 = j.str.padEnd(5);
            console.log(`${part1} ** ${part2} =   ${ans}`);
        }
    }
}

zeroPowerZero();