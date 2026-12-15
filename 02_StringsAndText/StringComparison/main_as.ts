// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function show<T>(v: T): string {
  if (isString<T>()) return "'" + changetype<string>(v) + "'";
  return v.toString();
}

function compare<T>(a: T, b: T): void {
  console.log("");
  if (a < b) console.log(show(a) + " is strictly less than " + show(b));
  if (a <= b) console.log(show(a) + " is less than or equal to " + show(b));
  if (a > b) console.log(show(a) + " is strictly greater than " + show(b));
  if (a >= b) console.log(show(a) + " is greater than or equal to " + show(b));
  if (a == b) console.log(show(a) + " is equal to " + show(b));
  if (a != b) console.log(show(a) + " is not equal to " + show(b));
}

compare<string>("YUP", "YUP");
compare<string>("BALL", "BELL");
compare<string>("24", "123");
compare<i32>(24, 123);
compare<i32>(5, 5);
