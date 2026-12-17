// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The stack is printed as main_py does: a list of floats in Python's repr (".0" added to whole numbers).
const e: string = '3 4 2 * 1 5 - 2 3 ^ ^ / +';
const s: number[] = [], tokens: string[] = e.split(' ');
const repr = (n: number): string => Number.isInteger(n) ? n.toFixed(1) : String(n);
for (const t of tokens) {
  const n = Number(t);
  if (!isNaN(n)) {
    s.push(n);
  } else {
    if (s.length < 2) {
      throw new Error(`${t}: ${s}: insufficient operands.`);
    }
    const o2 = s.pop()!, o1 = s.pop()!;
    switch (t) {
      case '+': s.push(o1 + o2); break;
      case '-': s.push(o1 - o2); break;
      case '*': s.push(o1 * o2); break;
      case '/': s.push(o1 / o2); break;
      case '^': s.push(Math.pow(o1, o2)); break;
      default: throw new Error(`Unrecognized operator: [${t}]`);
    }
  }
  console.log(`${t} [${s.map(repr).join(', ')}]`);
}

if (s.length > 1) {
  throw new Error(`${s}: insufficient operators.`);
}
