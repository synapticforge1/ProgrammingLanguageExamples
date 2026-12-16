// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
class Parser {
  s: string;
  pos: i32 = 0;
  env: Map<string, i64>;

  constructor(s: string, env: Map<string, i64>) {
    this.s = s;
    this.env = env;
  }

  run(): i64 {
    const v = this.parsePower();
    this.skip();
    if (this.pos != this.s.length) throw new Error("trailing input");
    return v;
  }

  skip(): void {
    while (this.pos < this.s.length && this.s.charCodeAt(this.pos) == 32) this.pos++;
  }

  isDigit(c: i32): bool {
    return c >= 48 && c <= 57;
  }

  isAlpha(c: i32): bool {
    return (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95;
  }

  parseAtom(): i64 {
    this.skip();
    if (this.pos < this.s.length && this.isDigit(this.s.charCodeAt(this.pos))) {
      let v: i64 = 0;
      while (this.pos < this.s.length && this.isDigit(this.s.charCodeAt(this.pos))) {
        v = v * 10 + <i64>(this.s.charCodeAt(this.pos) - 48);
        this.pos++;
      }
      return v;
    }
    if (this.pos < this.s.length && this.isAlpha(this.s.charCodeAt(this.pos))) {
      const start = this.pos;
      while (
        this.pos < this.s.length &&
        (this.isAlpha(this.s.charCodeAt(this.pos)) || this.isDigit(this.s.charCodeAt(this.pos)))
      ) {
        this.pos++;
      }
      const name = this.s.substring(start, this.pos);
      if (!this.env.has(name)) throw new Error("unbound name");
      return this.env.get(name);
    }
    if (this.pos < this.s.length && this.s.charCodeAt(this.pos) == 40) {
      this.pos++;
      const v = this.parsePower();
      this.skip();
      if (this.pos >= this.s.length || this.s.charCodeAt(this.pos) != 41) throw new Error("expected )");
      this.pos++;
      return v;
    }
    throw new Error("syntax error");
  }

  // power := atom [ "**" power ]   (right associative)
  parsePower(): i64 {
    const base = this.parseAtom();
    this.skip();
    if (this.pos + 1 < this.s.length && this.s.charCodeAt(this.pos) == 42 && this.s.charCodeAt(this.pos + 1) == 42) {
      this.pos += 2;
      const e = this.parsePower();
      let r: i64 = 1;
      for (let i: i64 = 0; i < e; i++) r *= base;
      return r;
    }
    return base;
  }
}

function evalIn(code: string, env: Map<string, i64>): i64 {
  return new Parser(code, env).run();
}

function evalWithX(code: string, a: i64, b: i64): i64 {
  const envA = new Map<string, i64>();
  envA.set("x", a);
  const envB = new Map<string, i64>();
  envB.set("x", b);
  return evalIn(code, envB) - evalIn(code, envA);
}

console.log(evalWithX("2 ** x", 3, 5).toString());
