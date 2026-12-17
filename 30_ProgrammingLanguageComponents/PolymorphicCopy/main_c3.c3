// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no inheritance: T, S1 and S2 are one struct whose first field points to a table with the class name and
// its speak function, and clone copies the whole struct, so the copy keeps the same table and so the same class.
import std::io;

alias SpeakFn = fn void(Obj*);

struct VTable {
    String name;
    SpeakFn speak;
}

struct Obj {
    VTable* vt;
    String myValue;
}

fn void tSpeak(Obj* o) { io::printfn("%s Hello %s", o.vt.name, o.myValue); }
fn void s1Speak(Obj* o) { io::printfn("%s Meow %s", o.vt.name, o.myValue); }
fn void s2Speak(Obj* o) { io::printfn("%s Woof %s", o.vt.name, o.myValue); }

VTable tVt = { "T", &tSpeak };
VTable s1Vt = { "S1", &s1Speak };
VTable s2Vt = { "S2", &s2Speak };

fn Obj* newObj(VTable* vt)
{
    Obj* o = mem::new(Obj);
    o.vt = vt;
    o.myValue = "I'm a T.";
    return o;
}

fn Obj* clone(Obj* o)
{
    Obj* c = mem::new(Obj);
    *c = *o;
    return c;
}

fn void main()
{
    io::printn("creating initial objects of types S1, S2, and T");
    Obj* a = newObj(&s1Vt);
    a.myValue = "Green";
    a.vt.speak(a);

    Obj* b = newObj(&s2Vt);
    b.myValue = "Blue";
    b.vt.speak(b);

    Obj* u = newObj(&tVt);
    u.myValue = "Purple";
    u.vt.speak(u);

    io::printn("Making copy of a as u, colors and types should match");
    free(u);
    u = clone(a);
    u.vt.speak(u);
    a.vt.speak(a);
    io::printn("Assigning new color to u, A's color should be unchanged.");
    u.myValue = "Orange";
    u.vt.speak(u);
    a.vt.speak(a);

    io::printn("Assigning u to reference same object as b, colors and types should match");
    free(u);
    u = b;
    u.vt.speak(u);
    b.vt.speak(b);
    io::printn("Assigning new color to u. Since u,b references same object b's color changes as well");
    u.myValue = "Yellow";
    u.vt.speak(u);
    b.vt.speak(b);
    free(a);
    free(b);
}
