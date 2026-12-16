// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Entry {
  constructor(public prec: i32, public expr: string, public rep: string) {}
}

function precOf(tok: string): i32 {
  if (tok == "^") return 4;
  if (tok == "*" || tok == "/") return 3;
  if (tok == "+" || tok == "-") return 2;
  return 0;
}

function parseRPN(e: string): string {
  const stack = new Array<Entry>();
  console.log("TOKEN  STACK");
  const toks = e.split(" ");
  for (let i = 0; i < toks.length; i++) {
    const tok = toks[i];
    const p = precOf(tok);
    if (p != 0) {
      const rAssoc = tok == "^";
      const rhs = stack.pop();
      const lhs = stack[stack.length - 1];
      if (lhs.prec < p || (lhs.prec == p && rAssoc)) {
        lhs.expr = "(" + lhs.expr + ")";
      }
      lhs.rep = "Node(" + rhs.rep + ",'" + tok + "'," + lhs.rep + ")";
      lhs.expr = lhs.expr + " " + tok + " ";
      if (rhs.prec < p || (rhs.prec == p && !rAssoc)) {
        lhs.expr = lhs.expr + "(" + rhs.expr + ")";
      } else {
        lhs.expr = lhs.expr + rhs.expr;
      }
      lhs.prec = p;
    } else {
      stack.push(new Entry(9, tok, "'" + tok + "'"));
    }
    let line = tok.padEnd(7) + "[";
    for (let k = 0; k < stack.length; k++) {
      if (k > 0) line += ", ";
      line += stack[k].rep;
    }
    console.log(line + "]");
  }
  return stack[0].expr;
}

const tests: string[] = ["3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"];
for (let i = 0; i < tests.length; i++) {
  if (i > 0) console.log("");
  const result = parseRPN(tests[i]);
  console.log("Input:  " + tests[i]);
  console.log("Output: " + result);
}
