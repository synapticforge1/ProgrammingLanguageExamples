// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
{
  const s: i32[] = [1, 2, 2, 3, 4, 4, 5];

  // There is no output as 'prev' is created anew each time
  // around the loop and set to zero.
  for (let i = 0; i < s.length; i++) {
    const curr = s[i];
    let prev: i32 = 0;
    if (i > 0 && curr == prev) {
      console.log(i.toString());
    }
    prev = curr;
  }

  // Now 'prev' is created only once and reassigned
  // each time around the loop producing the desired output.
  let prev: i32 = 0;
  for (let i = 0; i < s.length; i++) {
    const curr = s[i];
    if (i > 0 && curr == prev) {
      console.log(i.toString());
    }
    prev = curr;
  }
}
