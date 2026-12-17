// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala rejects class names shorter than three letters, so the classes are Base, Sub1 and Sub2; classname() returns
// the names T, S1 and S2 of the shared program.
public class Base : Object {
    public string myValue = "I'm a T.";
    public virtual string classname () { return "T"; }
    public virtual void speak () { print ("%s Hello %s\n", classname (), myValue); }
    public virtual Base clone () { var t = new Base (); t.myValue = myValue; return t; }
}

public class Sub1 : Base {
    public override string classname () { return "S1"; }
    public override void speak () { print ("%s Meow %s\n", classname (), myValue); }
    public override Base clone () { var t = new Sub1 (); t.myValue = myValue; return t; }
}

public class Sub2 : Base {
    public override string classname () { return "S2"; }
    public override void speak () { print ("%s Woof %s\n", classname (), myValue); }
    public override Base clone () { var t = new Sub2 (); t.myValue = myValue; return t; }
}

void main () {
    print ("creating initial objects of types S1, S2, and T\n");
    Base a = new Sub1 ();
    a.myValue = "Green";
    a.speak ();

    Base b = new Sub2 ();
    b.myValue = "Blue";
    b.speak ();

    Base u = new Base ();
    u.myValue = "Purple";
    u.speak ();

    print ("Making copy of a as u, colors and types should match\n");
    u = a.clone ();
    u.speak ();
    a.speak ();
    print ("Assigning new color to u, A's color should be unchanged.\n");
    u.myValue = "Orange";
    u.speak ();
    a.speak ();

    print ("Assigning u to reference same object as b, colors and types should match\n");
    u = b;
    u.speak ();
    b.speak ();
    print ("Assigning new color to u. Since u,b references same object b's color changes as well\n");
    u.myValue = "Yellow";
    u.speak ();
    b.speak ();
}
