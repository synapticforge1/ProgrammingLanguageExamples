// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function checkIsin(a) {
  if (a.length !== 12) return false;
  const s = [];
  for (let i = 0; i < 12; i++) {
    const c = a.charCodeAt(i);
    if (c >= 48 && c <= 57) {
      if (i < 2) return false;
      s.push(c - 48);
    } else if (c >= 65 && c <= 90) {
      if (i === 11) return false;
      const k = c - 55;
      s.push(Math.floor(k / 10), k % 10);
    } else {
      return false;
    }
  }

  let v = 0;
  for (let i = s.length - 2; i >= 0; i -= 2) {
    const k = 2 * s[i];
    v += k > 9 ? k - 9 : k;
  }
  for (let i = s.length - 1; i >= 0; i -= 2) {
    v += s[i];
  }
  return v % 10 === 0;
}

const tests = ["US0378331005", "US0373831005", "U50378331005", "US03378331005",
               "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040"];
console.log("[" + tests.map((t) => (checkIsin(t) ? "True" : "False")).join(", ") + "]");
