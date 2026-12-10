// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
/**
 * Validates an ISIN string using the Luhn algorithm.
 */
export function checkIsin(isin: string): boolean {
  if (isin.length !== 12) return false;

  const digits: number[] = [];

  for (let i = 0; i < isin.length; i++) {
    const char = isin[i];
    const code = char.charCodeAt(0);

    if (code >= 48 && code <= 57) { // 0-9
      if (i < 2) return false; // First two must be alpha
      digits.push(code - 48);
    } else if (code >= 65 && code <= 90) { // A-Z
      if (i === 11) return false; // Last one must be a digit
      const val = code - 55;
      digits.push(Math.floor(val / 10));
      digits.push(val % 10);
    } else {
      return false; // Invalid character
    }
  }

  // Luhn Algorithm
  let sum = 0;
  const reversed = digits.reverse();
  for (let i = 0; i < reversed.length; i++) {
    let val = reversed[i];
    if (i % 2 === 1) {
      val *= 2;
      if (val > 9) val -= 9;
    }
    sum += val;
  }

  return sum % 10 === 0;
}

// Test cases
const testIsins = [
  "US0378331005", "US0373831005", "U50378331005", 
  "US03378331005", "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040"
];
console.log("[" + testIsins.map((s) => (checkIsin(s) ? "True" : "False")).join(", ") + "]");
// Output: [true, false, false, false, true, true, true]