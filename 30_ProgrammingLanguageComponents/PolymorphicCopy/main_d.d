// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC duplicate() that returns new S is kept; T, S1 and S2 of the shared program replace T and S.
import std.stdio;

class T {
    string myValue = "I'm a T.";
    string name() { return "T"; }
    void speak() { writeln(name(), " Hello ", myValue); }
    T duplicate() { auto t = new T; t.myValue = myValue; return t; }
}

class S1 : T {
    override string name() { return "S1"; }
    override void speak() { writeln(name(), " Meow ", myValue); }
    override T duplicate() { auto t = new S1; t.myValue = myValue; return t; }
}

class S2 : T {
    override string name() { return "S2"; }
    override void speak() { writeln(name(), " Woof ", myValue); }
    override T duplicate() { auto t = new S2; t.myValue = myValue; return t; }
}

void main () {
    writeln("creating initial objects of types S1, S2, and T");
    T a = new S1;
    a.myValue = "Green";
    a.speak();

    T b = new S2;
    b.myValue = "Blue";
    b.speak();

    T u = new T;
    u.myValue = "Purple";
    u.speak();

    writeln("Making copy of a as u, colors and types should match");
    u = a.duplicate();
    u.speak();
    a.speak();
    writeln("Assigning new color to u, A's color should be unchanged.");
    u.myValue = "Orange";
    u.speak();
    a.speak();

    writeln("Assigning u to reference same object as b, colors and types should match");
    u = b;
    u.speak();
    b.speak();
    writeln("Assigning new color to u. Since u,b references same object b's color changes as well");
    u.myValue = "Yellow";
    u.speak();
    b.speak();
}
