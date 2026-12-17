// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC clone(obj) copies an object key by key into a plain {} and so loses its class; here the copy takes
// the prototype of the original (Object.create(Object.getPrototypeOf(obj))) so that the copy is of the same class.
function clone(obj){
    if (obj == null || typeof(obj) != 'object')
        return obj;

    var temp = Object.create(Object.getPrototypeOf(obj));
    for (var key in obj)
        temp[key] = clone(obj[key]);
    return temp;
}

class T {
    constructor() { this.myValue = "I'm a T."; }
    classname() { return this.constructor.name; }
    speak() { console.log(this.classname(), "Hello", this.myValue); }
    clone() { return clone(this); }
}

class S1 extends T {
    speak() { console.log(this.classname(), "Meow", this.myValue); }
}

class S2 extends T {
    speak() { console.log(this.classname(), "Woof", this.myValue); }
}

console.log("creating initial objects of types S1, S2, and T");
var a = new S1();
a.myValue = "Green";
a.speak();

var b = new S2();
b.myValue = "Blue";
b.speak();

var u = new T();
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
