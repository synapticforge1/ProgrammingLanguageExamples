// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no closures over locals, so the timed actions are selected by number.
const reps: i32 = 10000;
let sink: f64 = 0;

function nothing(): void {}

function identity(x: i32): i32 {
  return x;
}

function qsort(l: i32[]): i32[] {
  if (l.length <= 1) return l;
  const lt: i32[] = [];
  const ge: i32[] = [];
  for (let i = 1; i < l.length; i++) {
    if (l[i] < l[0]) lt.push(l[i]);
    else ge.push(l[i]);
  }
  const out = qsort(lt);
  out.push(l[0]);
  const hi = qsort(ge);
  for (let i = 0; i < hi.length; i++) out.push(hi[i]);
  return out;
}

function range(n: i32): i32[] {
  const v: i32[] = [];
  for (let i = 0; i < n; i++) v.push(i);
  return v;
}

function act(which: i32, arg: i32): void {
  if (which == 0) nothing();
  else if (which == 1) sink += identity(arg);
  else if (which == 2) sink += Math.pow(2, arg);
  else sink += qsort(range(arg)).length;
}

// microseconds per call of action number which, measured with performance.now()
function report(label: string, which: i32, arg: i32): void {
  const start = performance.now();
  for (let i = 0; i < reps; i++) act(which, arg);
  const end = performance.now();
  process.stderr.write(label + " takes " + (((end - start) * 1000) / reps).toString() + " microseconds per call\n");
}

console.log("nothing() -> none");
report("nothing()", 0, 0);
console.log("identity(1) -> " + identity(1).toString());
report("identity(1)", 1, 1);
console.log("pow(2, 30) -> " + (<i64>Math.pow(2, 30)).toString());
report("pow(2, 30)", 2, 30);
for (let n = 0; n < 10; n++) {
  console.log("qsort(range(" + n.toString() + ")) -> [" + qsort(range(n)).join(", ") + "]");
  report("qsort(range(" + n.toString() + "))", 3, n);
}
