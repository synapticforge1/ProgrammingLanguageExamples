// Per-folder exceptions to scripts/verify.ts, each approved by the owner (cmem/design-decisions.md).
// timeout: seconds per step for that folder (VERIFY_TIMEOUT still overrides it).
// exempt: languages not run for that folder, with the reason; verify reports them as "exempt", which counts as passing.
// noExpected: why the folder has no expected_output.txt; without it such a folder fails as "no-expected" (D29).
// Keys are folder paths relative to the repository, with forward slashes.
export const EXCEPTIONS: Record<string, { timeout?: number; exempt?: Record<string, string>; noExpected?: string }> = {
  // D20: n = 100..600 is about 1e11 innermost steps. WASM (no threads in WASI preview 1) takes about 143 s;
  // Nu's interpreter would take hours (n = 160 alone takes about 26 s).
  "33_ConcurrencyAndPerformance/_SpeedTest/_Calc_N": {
    timeout: 300,
    exempt: { nu: "the interpreter cannot finish n = 300..600 in reasonable time (D20)" },
  },
  // D22: Nu scores about 12.7 million permutations twice at N = 7 and takes about 6.5 min; the owner chose a longer
  // timeout over an exemption, so Nu is still checked.
  "15_CombinatoricsAndPuzzles/SuperpermutationMinimisation": { timeout: 480 },
  // D25: V (built without -prod) takes about 93 s for about 8.3 million double SHA-256s; the owner chose a longer timeout.
  "21_HashingChecksumsAndValidation/miniMiner": { timeout: 240 },
};
