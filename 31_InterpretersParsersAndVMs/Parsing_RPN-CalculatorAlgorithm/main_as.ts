// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript on WASI. f64.toString() is Python's float repr here (shortest text, ".0" on whole numbers).
const ops: string[] = ["+", "-", "*", "/", "^"];

const a: f64[] = [];
const tokens = "3 4 2 * 1 5 - 2 3 ^ ^ / +".split(" ");
for (let i = 0; i < tokens.length; i++) {
  const c = tokens[i];
  if (ops.includes(c)) {
    const x = a.pop();
    const y = a.pop();
    if (c == "+") a.push(y + x);
    else if (c == "-") a.push(y - x);
    else if (c == "*") a.push(y * x);
    else if (c == "/") a.push(y / x);
    else a.push(Math.pow(y, x));
  } else {
    a.push(parseFloat(c));
  }
  let s = c + " [";
  for (let j = 0; j < a.length; j++) {
    if (j > 0) s += ", ";
    s += a[j].toString();
  }
  console.log(s + "]");
}
