// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
  op: string; // "n" for a number leaf
  value: f64;
  left: Node | null;
  right: Node | null;

  constructor(op: string, value: f64, left: Node | null, right: Node | null) {
    this.op = op;
    this.value = value;
    this.left = left;
    this.right = right;
  }

  eval(): f64 {
    if (this.op == "n") return this.value;
    const a = this.left!.eval();
    const b = this.right!.eval();
    if (this.op == "+") return a + b;
    if (this.op == "-") return a - b;
    if (this.op == "*") return a * b;
    return a / b;
  }
}

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
function stackPrec(op: string): i32 {
  return op == "(" ? 0 : (op == "+" || op == "-") ? 2 : 3;
}

// precedence an arriving operator reduces against (index 2 of main_py's tuple)
function arrivePrec(op: string): i32 {
  return op == "(" ? 8 : (op == "+" || op == "-") ? 2 : 3;
}

class Yaccer {
  operstak: Array<string> = new Array<string>();
  nodestak: Array<Node> = new Array<Node>();
  expectValue: bool = true; // state1 (a value or open paren) versus state2 (an operator or close paren)

  v(valStrg: string): void {
    if (!this.expectValue) { this.syntaxErr(valStrg); return; }
    this.nodestak.push(new Node("n", parseFloat(valStrg), null, null));
    this.expectValue = false;
  }

  o(operchar: string): void {
    if (this.expectValue) { this.syntaxErr(operchar); return; }
    this.redeuce(arrivePrec(operchar));
    this.operstak.push(operchar);
    this.expectValue = true;
  }

  po(operchar: string): void {
    if (!this.expectValue) { this.syntaxErr(operchar); return; }
    this.redeuce(arrivePrec(operchar));
    this.operstak.push(operchar);
    this.expectValue = true;
  }

  syntaxErr(char: string): void {
    console.log('parse error - near operator "' + char + '"');
  }

  pc(operchar: string): void {
    if (this.expectValue) { this.syntaxErr(operchar); return; }
    this.redeuce(1);
    if (this.operstak.length > 0) {
      this.operstak.pop(); // pop off open parenthesis
    } else {
      console.log("Error - no open parenthesis matches close parens.");
    }
    this.expectValue = false;
  }

  end(): Node {
    this.redeuce(0);
    return this.nodestak.pop();
  }

  redeuce(precidence: i32): void {
    while (this.operstak.length > 0) {
      const tailOper = this.operstak[this.operstak.length - 1];
      if (stackPrec(tailOper) < precidence) break;
      this.operstak.pop();
      const vrgt = this.nodestak.pop();
      const vlft = this.nodestak.pop();
      this.nodestak.push(new Node(tailOper, 0, vlft, vrgt));
    }
  }
}

function lex(exprssn: string, p: Yaccer): Node {
  let bgn: i32 = -1;
  let cp: i32 = -1;
  for (let i = 0; i < exprssn.length; i++) {
    const c = exprssn.charAt(i);
    cp += 1;
    if ("+-/*()".includes(c)) {
      if (bgn >= 0) {
        p.v(exprssn.substring(bgn, cp));
        bgn = -1;
      }
      if (c == "(") p.po(c);
      else if (c == ")") p.pc(c);
      else p.o(c);
    } else if (c == " " || c == "\t") {
      if (bgn >= 0) {
        p.v(exprssn.substring(bgn, cp));
        bgn = -1;
      }
    } else if ("0123456789".includes(c)) {
      if (bgn < 0) bgn = cp;
    } else {
      console.log("Invalid character in expression");
      if (bgn >= 0) {
        p.v(exprssn.substring(bgn, cp));
        bgn = -1;
      }
    }
  }
  if (bgn >= 0) {
    p.v(exprssn.substring(bgn, cp + 1));
    bgn = -1;
  }
  return p.end();
}

function fmt(x: f64): string {
  return x == Math.floor(x) ? (x as i64).toString() : x.toString();
}

const expr = "(1+3)*7";
const astTree = lex(expr, new Yaccer());
console.log(expr + " = " + fmt(astTree.eval()));
