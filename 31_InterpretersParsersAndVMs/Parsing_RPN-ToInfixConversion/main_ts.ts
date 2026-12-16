// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
interface Entry {
  prec: number;
  expr: string;
  rep: string;
}

const opa: Record<string, { prec: number; rAssoc: boolean }> = {
  "^": { prec: 4, rAssoc: true },
  "*": { prec: 3, rAssoc: false },
  "/": { prec: 3, rAssoc: false },
  "+": { prec: 2, rAssoc: false },
  "-": { prec: 2, rAssoc: false },
};

const nPrec = 9;

function parseRPN(e: string): string {
  const stack: Entry[] = [];
  console.log("TOKEN  STACK");
  for (const tok of e.split(/\s+/)) {
    const op = opa[tok];
    if (op !== undefined) {
      const rhs = stack.pop()!;
      const lhs = stack[stack.length - 1];
      if (lhs.prec < op.prec || (lhs.prec === op.prec && op.rAssoc)) {
        lhs.expr = "(" + lhs.expr + ")";
      }
      lhs.rep = "Node(" + rhs.rep + ",'" + tok + "'," + lhs.rep + ")";
      lhs.expr += " " + tok + " ";
      if (rhs.prec < op.prec || (rhs.prec === op.prec && !op.rAssoc)) {
        lhs.expr += "(" + rhs.expr + ")";
      } else {
        lhs.expr += rhs.expr;
      }
      lhs.prec = op.prec;
    } else {
      stack.push({ prec: nPrec, expr: tok, rep: "'" + tok + "'" });
    }
    console.log(tok.padEnd(7) + "[" + stack.map((s) => s.rep).join(", ") + "]");
  }
  return stack[0].expr;
}

const tests = ["3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"];
tests.forEach((t, i) => {
  if (i > 0) console.log("");
  const result = parseRPN(t);
  console.log("Input:  " + t);
  console.log("Output: " + result);
});
