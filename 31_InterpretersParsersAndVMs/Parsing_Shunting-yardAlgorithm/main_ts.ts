// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type OpInfo = { prec: number; assoc: "L" | "R" };

const ops: Record<string, OpInfo> = {
  "^": { prec: 4, assoc: "R" },
  "*": { prec: 3, assoc: "L" },
  "/": { prec: 3, assoc: "L" },
  "+": { prec: 2, assoc: "L" },
  "-": { prec: 2, assoc: "L" },
  "(": { prec: 9, assoc: "L" },
  ")": { prec: 0, assoc: "L" },
};

// the steps: token, action, RPN output, operator stack, notes
type Row = [string, string, string, string, string];

function shunting(tokens: string[]): Row[] {
  const outq: string[] = [];
  const stack: string[] = [];
  const table: Row[] = [["TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"]];
  const row = (v: string, action: string, note: string) =>
    table.push([v, action, outq.join(" "), stack.join(" "), note]);
  for (const token of tokens) {
    if (!(token in ops)) {
      outq.push(token);
      row(token, "Add number to output", "");
      continue;
    }
    const { prec: p1, assoc: a1 } = ops[token];
    let v = token;
    let note = "Pop ops from stack to output";
    while (stack.length > 0) {
      const t2 = stack[stack.length - 1];
      const p2 = ops[t2].prec;
      if (!((a1 === "L" && p1 <= p2) || (a1 === "R" && p1 < p2))) break;
      if (token !== ")" && t2 === "(") break;
      stack.pop();
      if (t2 !== "(") {
        outq.push(t2);
        row(v, "(Pop op)", note);
        v = note = "";
      } else {
        row(v, '(Pop & discard "(")', note);
        break;
      }
    }
    if (token !== ")") {
      stack.push(token);
      row(v, "Push op token to stack", "");
    } else {
      row(v, 'Discard ")"', "");
    }
  }
  let note = "Drain stack to output";
  while (stack.length > 0) {
    const t2 = stack.pop()!;
    outq.push(t2);
    row("", "(Pop op)", note);
    note = "";
  }
  return table;
}

const infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
console.log(`For infix expression: '${infix}'\n`);
const rp = shunting(infix.trim().split(/\s+/));
const widths = [0, 1, 2, 3, 4].map((i) => Math.max(...rp.map((r) => r[i].length)));
console.log(rp[0].map((c, i) => {
  const pad = widths[i] - c.length;
  const left = Math.floor(pad / 2);
  return " ".repeat(left) + c + " ".repeat(pad - left);
}).join(" "));
for (const r of rp.slice(1)) {
  console.log(r.map((c, i) => c.padEnd(widths[i])).join(" "));
}
console.log(`\n The final output RPN is: '${rp[rp.length - 1][2]}'`);
