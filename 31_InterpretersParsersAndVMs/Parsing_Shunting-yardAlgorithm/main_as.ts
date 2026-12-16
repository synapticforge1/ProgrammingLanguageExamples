// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no closures over locals and no tuples: the state sits in module-level arrays, and the
// steps are rows of five strings.
const outq: string[] = [];
const stack: string[] = [];
// the steps: token, action, RPN output, operator stack, notes
const table: string[][] = [["TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"]];

function prec(t: string): i32 {
  if (t == "^") return 4;
  if (t == "*" || t == "/") return 3;
  if (t == "+" || t == "-") return 2;
  if (t == "(") return 9;
  if (t == ")") return 0;
  return -1; // a number
}

function row(v: string, action: string, note: string): void {
  table.push([v, action, outq.join(" "), stack.join(" "), note]);
}

function shunting(tokens: string[]): void {
  for (let k = 0; k < tokens.length; k++) {
    const token = tokens[k];
    const p1 = prec(token);
    if (p1 < 0) {
      outq.push(token);
      row(token, "Add number to output", "");
      continue;
    }
    const right = token == "^";
    let v = token;
    let note = "Pop ops from stack to output";
    while (stack.length > 0) {
      const t2 = stack[stack.length - 1];
      const p2 = prec(t2);
      if (!((!right && p1 <= p2) || (right && p1 < p2))) break;
      if (token != ")" && t2 == "(") break;
      stack.pop();
      if (t2 != "(") {
        outq.push(t2);
        row(v, "(Pop op)", note);
        v = "";
        note = "";
      } else {
        row(v, '(Pop & discard "(")', note);
        break;
      }
    }
    if (token != ")") {
      stack.push(token);
      row(v, "Push op token to stack", "");
    } else {
      row(v, 'Discard ")"', "");
    }
  }
  let note = "Drain stack to output";
  while (stack.length > 0) {
    outq.push(stack.pop());
    row("", "(Pop op)", note);
    note = "";
  }
}

function spaces(n: i32): string {
  let s = "";
  for (let i = 0; i < n; i++) s += " ";
  return s;
}

const infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
console.log("For infix expression: '" + infix + "'\n");
shunting(infix.split(" "));
const widths: i32[] = [0, 0, 0, 0, 0];
for (let r = 0; r < table.length; r++) {
  for (let i = 0; i < 5; i++) {
    if (table[r][i].length > widths[i]) widths[i] = table[r][i].length;
  }
}
let line = "";
for (let i = 0; i < 5; i++) {
  const pad = widths[i] - table[0][i].length;
  const left = pad / 2;
  if (i > 0) line += " ";
  line += spaces(left) + table[0][i] + spaces(pad - left);
}
console.log(line);
for (let r = 1; r < table.length; r++) {
  line = "";
  for (let i = 0; i < 5; i++) {
    if (i > 0) line += " ";
    line += table[r][i] + spaces(widths[i] - table[r][i].length);
  }
  console.log(line);
}
console.log("\n The final output RPN is: '" + table[table.length - 1][2] + "'");
