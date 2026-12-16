// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
class Evaluator {
  s: string;
  a: i32;
  b: i32;
  pos: i32 = 0;

  constructor(s: string, a: i32, b: i32) {
    this.s = s;
    this.a = a;
    this.b = b;
  }

  peek(): i32 {
    while (this.pos < this.s.length && this.s.charCodeAt(this.pos) == 32) this.pos++;
    return this.pos < this.s.length ? this.s.charCodeAt(this.pos) : 0;
  }

  unary(): i32 {
    const c = this.peek();
    if (c == 45) {
      this.pos++;
      return -this.unary();
    }
    if (c >= 48 && c <= 57) {
      let n: i32 = 0;
      while (this.pos < this.s.length && this.s.charCodeAt(this.pos) >= 48 && this.s.charCodeAt(this.pos) <= 57) {
        n = n * 10 + (this.s.charCodeAt(this.pos) - 48);
        this.pos++;
      }
      return n;
    }
    if (c >= 97 && c <= 122) {
      const start = this.pos;
      while (this.pos < this.s.length && this.s.charCodeAt(this.pos) >= 97 && this.s.charCodeAt(this.pos) <= 122) this.pos++;
      const name = this.s.substring(start, this.pos);
      if (name == "abs") {
        if (this.peek() != 40) throw new Error("expected (");
        this.pos++;
        const v = this.expr();
        if (this.peek() != 41) throw new Error("expected )");
        this.pos++;
        return v < 0 ? -v : v;
      }
      if (name == "a") return this.a;
      if (name == "b") return this.b;
      throw new Error("unknown name");
    }
    throw new Error("unexpected character");
  }

  expr(): i32 {
    let v = this.unary();
    while (this.peek() == 42) {
      this.pos++;
      v *= this.unary();
    }
    return v;
  }

  run(): i32 {
    const v = this.expr();
    if (this.peek() != 0) throw new Error("trailing input");
    return v;
  }
}

const a: i32 = -5;
const b: i32 = 7;
console.log(new Evaluator("abs(a * b)", a, b).run().toString());
