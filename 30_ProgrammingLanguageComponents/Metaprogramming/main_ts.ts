// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_kt.kt (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// TypeScript's conventional metaprogramming: decorators (they rewrite a method when the class is defined) and
// conditional/mapped types (the compiler computes types, which are erased at run time).
// Note (Node 22): Node cannot run decorators in a .ts file (syntax error); Bun can.
function logged<This, Args extends unknown[], R>(f: (this: This, ...a: Args) => R, ctx: ClassMethodDecoratorContext) {
  return function (this: This, ...a: Args): R {
    const r = f.call(this, ...a);
    console.log(`${String(ctx.name)}(${a.join(", ")}) -> ${r}`);
    return r;
  };
}

class Calc {
  @logged add(a: number, b: number) { return a + b; }
  @logged mul(a: number, b: number) { return a * b; }
}

type Getters<T> = { [K in keyof T as `get${Capitalize<string & K>}`]: () => T[K] };
const p = { name: "Dave", age: 40 };
const g: Getters<typeof p> = { getName: () => p.name, getAge: () => p.age };

const c = new Calc();
c.add(2, 3);
c.mul(4, 5);
console.log(Object.keys(g).join(" "), g.getName(), g.getAge());
