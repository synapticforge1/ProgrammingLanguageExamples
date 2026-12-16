// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Sexp = string | number | Sexp[];

const termRegex = /\s*(?:(\()|(\))|(-?\d+\.\d+|-?\d+)|("[^"]*")|([^(^)\s]+))/g;

function parseSexp(sexp: string): Sexp {
  const stack: Sexp[][] = [];
  let out: Sexp[] = [];
  for (const m of sexp.matchAll(termRegex)) {
    if (m[1] !== undefined) {
      stack.push(out);
      out = [];
    } else if (m[2] !== undefined) {
      if (stack.length === 0) throw new Error("Trouble with nesting of brackets");
      const tmpout = out;
      out = stack.pop()!;
      out.push(tmpout);
    } else if (m[3] !== undefined) {
      out.push(parseFloat(m[3]));
    } else if (m[4] !== undefined) {
      out.push(m[4].slice(1, -1));
    } else {
      out.push(m[5]);
    }
  }
  if (stack.length !== 0) throw new Error("Trouble with nesting of brackets");
  return out[0];
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
function reprSexp(exp: Sexp): string {
  if (Array.isArray(exp)) return "[" + exp.map(reprSexp).join(", ") + "]";
  if (typeof exp === "string") return "'" + exp + "'";
  return String(exp);
}

function printSexp(exp: Sexp): string {
  if (Array.isArray(exp)) return "(" + exp.map(printSexp).join(" ") + ")";
  if (typeof exp === "string" && /[\s()]/.test(exp)) return '"' + exp + '"';
  return String(exp);
}

const sexp = ` ( ( data "quoted data" 123 4.5)
         (data (123 (4.5) "(more" "data)")))`;

console.log(`Input S-expression: '${sexp.replace(/\n/g, "\\n")}'`);
const parsed = parseSexp(sexp);
console.log("\nParsed to Python: " + reprSexp(parsed));
console.log(`\nThen back to: '${printSexp(parsed)}'`);
