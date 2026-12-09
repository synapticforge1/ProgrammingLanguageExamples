#! deno run
function no_args(): void {
}

no_args();

function fixed_args(x: any, y: any): void {
    console.log(`x=${x}, y=${y}`);
}

fixed_args(1, 2);

fixed_args(2, 1);

const myargs: [number, number] = [1, 2];
fixed_args(...myargs);

function opt_args(x: number = 1): void {
    console.log(x);
}

opt_args();
opt_args(3.141);

function var_args(...v: any[]): void {
    console.log(v);
}

var_args(1, 2, 3);
var_args(1, [2, 3]);
var_args();

fixed_args(2, 1);

if (1) {
    no_args();
}

function return_something(): number {
    return 1;
}
const x: number = return_something();

function is_builtin(x: Function): void {
    console.log(Object.getOwnPropertyNames(globalThis).includes(x.name));
}

is_builtin(Math.pow);
is_builtin(is_builtin);

function takes_anything(...args: any[]): void {
    args.forEach(each => {
        console.log(each);
    });
    // Assuming wrapped_fn is defined elsewhere in the code.
    // If not, this will result in a runtime error.
    wrapped_fn(...args);
}


