// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has default and optional arguments and rest parameters only as an array; no named arguments (the
// order is the declared one) and no closures over locals, so partial application is a class that keeps the first argument.
function fun1(): void {
  console.log("No arguments");
}

function fun2(i: i32): void {
  console.log("One argument = " + i.toString());
}

function fun3(i: i32, j: i32 = 0): void {
  console.log("One required argument = " + i.toString() + ", one optional argument = " + j.toString());
}

function fun4(v: Array<i32>): void {
  console.log("Variable number of arguments = [" + v.join(", ") + "]");
}

function fun5(i: i32): i32 {
  return i * i;
}

function fun6(i: i32, f: (x: i32) => i32): i32 {
  return f(i);
}

function fun7(i: i32): f64 {
  return i / 2.0;
}

class Fun8 {
  constructor(public x: string) {}
  call(y: string): string {
    return this.x + " " + y;
  }
}

fun1();              // no arguments
fun2(2);             // fixed number of arguments, one here
fun3(3);             // optional argument, default value used here
fun4([4, 5, 6]);     // variable number of arguments (an array)
fun3(7, 8);          // no named arguments in AssemblyScript
const b = false;
if (b) fun1(); else fun2(9);                        // statement context
console.log((1 + fun6(4, fun5) + 3).toString());    // first class context within an expression
console.log(fun5(5).toString());                    // obtaining return value
console.log(i32(Math.round(2.6)).toString());       // built-in function
fun1();              // subroutine (void)
console.log(fun7(11).toString());
console.log(new Fun8("Hello").call("world"));       // partial application
