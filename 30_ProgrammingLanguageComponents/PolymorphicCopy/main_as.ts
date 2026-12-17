// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class T {
  myValue: string = "I'm a T.";
  classname(): string { return "T"; }
  speak(): void { console.log(this.classname() + " Hello " + this.myValue); }
  clone(): T { const c = new T(); c.myValue = this.myValue; return c; }
}

class S1 extends T {
  classname(): string { return "S1"; }
  speak(): void { console.log(this.classname() + " Meow " + this.myValue); }
  clone(): T { const c = new S1(); c.myValue = this.myValue; return c; }
}

class S2 extends T {
  classname(): string { return "S2"; }
  speak(): void { console.log(this.classname() + " Woof " + this.myValue); }
  clone(): T { const c = new S2(); c.myValue = this.myValue; return c; }
}

console.log("creating initial objects of types S1, S2, and T");
const a: T = new S1();
a.myValue = "Green";
a.speak();

const b: T = new S2();
b.myValue = "Blue";
b.speak();

let u: T = new T();
u.myValue = "Purple";
u.speak();

console.log("Making copy of a as u, colors and types should match");
u = a.clone();
u.speak();
a.speak();
console.log("Assigning new color to u, A's color should be unchanged.");
u.myValue = "Orange";
u.speak();
a.speak();

console.log("Assigning u to reference same object as b, colors and types should match");
u = b;
u.speak();
b.speak();
console.log("Assigning new color to u. Since u,b references same object b's color changes as well");
u.myValue = "Yellow";
u.speak();
b.speak();
