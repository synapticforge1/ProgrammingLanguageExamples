// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no list comprehensions and no tuples or closures over locals: triples are flat Array<i32>
// (x, y, z, x, y, z ...). Triples1 is nested loops, Triples2 uses a bind helper taking a function, Triples3 filters every ordered candidate.
function show(label: string, flat: Array<i32>): void {
  let s = label + ": [";
  for (let i = 0; i < flat.length; i += 3) {
    if (i > 0) s += ", ";
    s += "(" + flat[i].toString() + ", " + flat[i + 1].toString() + ", " + flat[i + 2].toString() + ")";
  }
  console.log(s + "]");
}

function isTriple(x: i32, y: i32, z: i32): bool {
  return x * x + y * y == z * z;
}

// bind: call emit for each ordered x <= y <= z that satisfies the predicate
function bindTriples(n: i32, pred: (x: i32, y: i32, z: i32) => bool, out: Array<i32>): void {
  for (let x = 1; x <= n; x++) {
    for (let y = x; y <= n; y++) {
      for (let z = y; z <= n; z++) {
        if (pred(x, y, z)) {
          out.push(x);
          out.push(y);
          out.push(z);
        }
      }
    }
  }
}

const n: i32 = 20;

const t1 = new Array<i32>();
for (let x = 1; x <= n; x++) {
  for (let y = x; y <= n; y++) {
    for (let z = y; z <= n; z++) {
      if (x * x + y * y == z * z) {
        t1.push(x);
        t1.push(y);
        t1.push(z);
      }
    }
  }
}
show("Triples1", t1);

const t2 = new Array<i32>();
bindTriples(n, isTriple, t2);
show("Triples2", t2);

const t3 = new Array<i32>();
for (let a = 1; a <= n; a++) {
  for (let b = 1; b <= n; b++) {
    for (let c = 1; c <= n; c++) {
      if (isTriple(a, b, c) && a <= b && b <= c) {
        t3.push(a);
        t3.push(b);
        t3.push(c);
      }
    }
  }
}
show("Triples3", t3);
