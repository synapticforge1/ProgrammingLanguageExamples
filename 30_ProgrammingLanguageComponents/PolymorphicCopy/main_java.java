// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC Cloneable T with copy() calling super.clone() is kept; S1 and S2 replace S, and Main replaces PolymorphicCopy.
public class Main {
    public static void main(String[] args) {
        System.out.println("creating initial objects of types S1, S2, and T");
        T a = new S1();
        a.myValue = "Green";
        a.speak();

        T b = new S2();
        b.myValue = "Blue";
        b.speak();

        T u = new T();
        u.myValue = "Purple";
        u.speak();

        System.out.println("Making copy of a as u, colors and types should match");
        u = a.copy();
        u.speak();
        a.speak();
        System.out.println("Assigning new color to u, A's color should be unchanged.");
        u.myValue = "Orange";
        u.speak();
        a.speak();

        System.out.println("Assigning u to reference same object as b, colors and types should match");
        u = b;
        u.speak();
        b.speak();
        System.out.println("Assigning new color to u. Since u,b references same object b's color changes as well");
        u.myValue = "Yellow";
        u.speak();
        b.speak();
    }
}

class T implements Cloneable {
    public String myValue = "I'm a T.";
    public String name() { return "T"; }
    public void speak() { System.out.println(name() + " Hello " + myValue); }
    public T copy() {
        try {
            return (T)super.clone();
        } catch (CloneNotSupportedException e) {
            return null;
        }
    }
}

class S1 extends T {
    public String name() { return "S1"; }
    public void speak() { System.out.println(name() + " Meow " + myValue); }
}

class S2 extends T {
    public String name() { return "S2"; }
    public void speak() { System.out.println(name() + " Woof " + myValue); }
}
