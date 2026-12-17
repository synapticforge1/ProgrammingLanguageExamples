// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const bar = "▁▂▃▄▅▆▇█";

// AssemblyScript has no toFixed: six decimals by hand (values here are not negative).
function fixed6(v: f64): string {
  const ip = <i32>v;
  const fr = <i32>Math.round((v - <f64>ip) * 1000000.0);
  let f = fr.toString();
  while (f.length < 6) f = "0" + f;
  return ip.toString() + "." + f;
}

function sparkline(numbers: Array<f64>): string {
  let mn = numbers[0];
  let mx = numbers[0];
  for (let i = 0; i < numbers.length; i++) {
    if (numbers[i] < mn) mn = numbers[i];
    if (numbers[i] > mx) mx = numbers[i];
  }
  const extent = mx - mn;
  let sp = "";
  for (let i = 0; i < numbers.length; i++) {
    let k = <i32>((numbers[i] - mn) / extent * <f64>bar.length);
    if (k > bar.length - 1) k = bar.length - 1;
    sp += bar.charAt(k);
  }
  console.log("  min: " + fixed6(mn) + "; max: " + fixed6(mx));
  return sp;
}

const lines: Array<string> = [
  "0 0 1 1",
  " 0 1 19 20",
  " 0 999 4000 4999 7000 7999",
  "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1",
  "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ",
];
for (let l = 0; l < lines.length; l++) {
  const line = lines[l];
  console.log("");
  console.log("Numbers: " + line);
  const numbers = new Array<f64>();
  const toks = line.replaceAll(",", " ").split(" ");
  for (let i = 0; i < toks.length; i++) {
    if (toks[i].length > 0) numbers.push(parseFloat(toks[i]));
  }
  console.log("  " + sparkline(numbers));
}
