// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function checkIsin(isin: string): bool {
  if (isin.length != 12) return false;

  const digits = new Array<i32>();

  for (let i = 0; i < isin.length; i++) {
    const code = isin.charCodeAt(i);

    if (code >= 48 && code <= 57) {
      if (i < 2) return false;
      digits.push(code - 48);
    } else if (code >= 65 && code <= 90) {
      if (i == 11) return false;
      const val = code - 55;
      digits.push(val / 10);
      digits.push(val % 10);
    } else {
      return false;
    }
  }

  // Luhn algorithm, from the right
  let sum = 0;
  const n = digits.length;
  for (let i = 0; i < n; i++) {
    let val = digits[n - 1 - i];
    if (i % 2 == 1) {
      val *= 2;
      if (val > 9) val -= 9;
    }
    sum += val;
  }

  return sum % 10 == 0;
}

const testIsins: string[] = [
  "US0378331005", "US0373831005", "U50378331005",
  "US03378331005", "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040",
];
let out = "[";
for (let i = 0; i < testIsins.length; i++) {
  if (i > 0) out += ", ";
  out += checkIsin(testIsins[i]) ? "True" : "False";
}
out += "]";
console.log(out);
