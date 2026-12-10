// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
const MULTIPLICATION_TABLE = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
  [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
  [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
  [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
  [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
  [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
  [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
  [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
  [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];

const INV = [0, 4, 3, 2, 1, 5, 6, 7, 8, 9];

const PERMUTATION_TABLE = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
  [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
  [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
  [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
  [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
  [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
  [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

/**
 * Port of the verhoeffchecksum function from main_py.py
 */
export function verhoeffChecksum(
  n: number | string,
  validate = true,
  terse = true,
  verbose = false,
): boolean | number {
  if (verbose) {
    console.log(`\n${validate ? "Validation" : "Check digit"} calculations for ${n}:\n\n i  ni  p[i,ni]   c\n------------------`);
  }

  // Mimic Python logic: if not validating, append a 0 (n * 10)
  const numStr = validate ? String(n) : String(BigInt(n) * 10n);
  let c = 0;
  
  // Reverse the string characters
  const digits = numStr.split("").reverse();

  for (let i = 0; i < digits.length; i++) {
    const ni = parseInt(digits[i], 10);
    const p = PERMUTATION_TABLE[i % 8][ni];
    c = MULTIPLICATION_TABLE[c][p];

    if (verbose) {
      console.log(`${i.toString().padStart(2, " ")}  ${digits[i]}      ${p}    ${c}`);
    }
  }

  if (verbose && !validate) {
    console.log(`\ninv(${c}) = ${INV[c]}`);
  }

  if (!terse) {
    if (validate) {
      console.log(`\nThe validation for '${n}' is ${c === 0 ? "correct" : "incorrect"}.`);
    } else {
      console.log(`\nThe check digit for '${n}' is ${INV[c]}.`);
    }
  }

  return validate ? c === 0 : INV[c];
}

// Verification with same test cases as main_py.py
const testCases: [number, boolean, boolean, boolean][] = [
  [236, false, false, true],
  [2363, true, false, true],
  [2369, true, false, true],
  [12345, false, false, true],
  [123451, true, false, true],
  [123459, true, false, true],
  [123456789012, false, false, false],
  [1234567890120, true, false, false],
  [1234567890129, true, false, false],
];

for (const [n, va, t, ve] of testCases) {
  verhoeffChecksum(n, va, t, ve);
}