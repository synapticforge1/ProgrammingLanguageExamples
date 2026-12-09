function fun1(): void {
    console.log("No arguments");
}

function fun2(i: number): void {
    console.log(`One argument = ${i}`);
}

function fun3(i: number, j: number = 0): void {
    console.log(`One required argument = ${i}, one optional argument = ${j}`);
}

function fun4(...v: number[]): void {
    console.log(`Variable number of arguments = ${v}`);
}

function fun5(i: number): number {
    return i * i;
}

function fun6(i: number, f: (x: number) => number): number {
    return f(i);
}

function fun7(i: number): number {
    return i / 2.0;
}

function fun8(x: string): (y: string) => string {
    return (y: string) => x + " " + y;
}

(function main(): void {
    fun1();              // no arguments
    fun2(2);             // fixed number of arguments, one here
    fun3(3);             // optional argument, default value used here
    fun4(4, 5, 6);       // variable number of arguments
    fun3(8, 7);          // using named arguments, order unimportant in Kotlin, but in TypeScript order matters
    const b = false;
    if (b) fun1(); else fun2(9);        // statement context
    console.log(1 + fun6(4, fun5) + 3);  // first class context within an expression
    console.log(fun5(5));    // obtaining return value
    console.log(Math.round(2.5)); // using Math library for built-in functions
    fun1();              // calling sub-routine which has a void return type
    console.log(fun7(11));   // calling function with a return type of number
    console.log(fun8("Hello")("world"));   // partial application isn't supported natively but can be simulated like this
}).call()