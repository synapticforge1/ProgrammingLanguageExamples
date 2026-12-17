// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The JavaScript `with` statement is replaced by a plain lookup because modules are strict.
type Action = { w: string; n: string; m: number };

function tm(d: string, s: string, e: string, i: number, b: string, tape: string, ...r: string[]): void {
  console.log(d);
  if (i < 0 || i >= tape.length) return;
  const t: string[] = tape.split("");
  write(s, i, t);
  const p: Record<string, Action> = {};
  for (const rule of r) {
    const [st, rd, w, m, n] = rule.split(/[ .:,]+/);
    p[st + "." + rd] = { w, n, m: [0, 1, -1][1 + "RL".indexOf(m)] };
  }
  while (s != e) {
    const a = p[s + "." + t[i]];
    t[i] = a.w;
    s = a.n;
    i += a.m;
    if (i == -1) {
      i = 0;
      t.unshift(b);
    } else if (i == t.length) t[i] = b;
    write(s, i, t);
  }
  function write(s: string, i: number, t: string[]): void {
    let o = s + " \t ";
    t.forEach((c, k) => {
      o += (k == i ? "[" + c + "]" : c) + " ";
    });
    console.log(o);
  }
}

tm("incr machine\n", "q0", "qf", 0, "B", "111",
  "q0.1: 1, R, q0",
  "q0.B: 1, S, qf");
tm("\nbusy beaver\n", "a", "halt", 0, "0", "0",
  "a.0: 1, R, b",
  "a.1: 1, L, c",
  "b.0: 1, L, a",
  "b.1: 1, R, b",
  "c.0: 1, L, b",
  "c.1: 1, S, halt");
tm("\nsorting test\n", "A", "STOP", 0, "0", "22212212121212",
  "A.1: 1, R, A",
  "A.2: 3, R, B",
  "A.0: 0, L, E",
  "B.1: 1, R, B",
  "B.2: 2, R, B",
  "B.0: 0, L, C",
  "C.1: 2, L, D",
  "C.2: 2, L, C",
  "C.3: 2, L, E",
  "D.1: 1, L, D",
  "D.2: 2, L, D",
  "D.3: 1, R, A",
  "E.1: 1, L, E",
  "E.0: 0, R, STOP");
