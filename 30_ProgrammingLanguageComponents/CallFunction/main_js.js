// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution shows call forms (arguments.length, map, make_adder); the shared functions are defined
// here. JavaScript has no named arguments: an object parameter stands in.
var fun1 = function () { console.log("No arguments"); };

var fun2 = function (i) { console.log("One argument = " + i); };

var fun3 = function (o) {
    var j = o.j === undefined ? 0 : o.j;  // optional argument
    console.log("One required argument = " + o.i + ", one optional argument = " + j);
};

var fun4 = function () {  // RC: arguments.length / variable number of arguments
    console.log("Variable number of arguments = [" + Array.prototype.slice.call(arguments).join(", ") + "]");
};

var fun5 = function (i) { return i * i; };

var fun6 = function (i, f) { return f(i); };

var fun7 = function (i) { return i / 2.0; };

var fun8 = function (x) { return function (y) { return x + " " + y; }; };  // RC: make_adder

fun1();                    // no arguments
fun2(2);                   // fixed number of arguments, one here
fun3({ i: 3 });            // optional argument, default value used here
fun4(4, 5, 6);             // variable number of arguments
fun3({ j: 8, i: 7 });      // named arguments via an object
var b = false;
if (b) fun1(); else fun2(9);                     // statement context
console.log(1 + fun6(4, fun5) + 3);              // first class context within an expression
console.log(fun5(5));                            // obtaining return value
console.log(Math.round(2.6));                    // built-in function
fun1();                    // subroutine
console.log(fun7(11));
console.log(fun8("Hello")("world"));
