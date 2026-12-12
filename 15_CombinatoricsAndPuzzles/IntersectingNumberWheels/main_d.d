// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for current LDC (`do` instead of `body`) and the shared output format. See ATTRIBUTION.md.
import std.exception;
import std.range;
import std.stdio;
import std.string : join;

struct Wheel {
    private string[] values;
    private uint index;

    invariant {
        enforce(index < values.length, "index out of range");
    }

    this(string[] value...) in {
        enforce(value.length > 0, "Cannot create a wheel with no elements");
    } do {
        values = value;
    }

    enum empty = false;

    auto front() {
        return values[index];
    }

    void popFront() {
        index = (index + 1) % values.length;
    }
}

struct NamedWheel {
    private Wheel[char] wheels;
    char m;

    this(char c, Wheel w) {
        add(c, w);
        m = c;
    }

    void add(char c, Wheel w) {
        wheels[c] = w;
    }

    enum empty = false;

    auto front() {
        auto v = wheels[m].front;
        char c = v[0];
        while ('A' <= c && c <= 'Z') {
            v = wheels[c].front;
            c = v[0];
        }
        return v;
    }

    void popFront() {
        auto v = wheels[m].front;
        wheels[m].popFront;

        char c = v[0];
        while ('A' <= c && c <= 'Z') {
            auto d = wheels[c].front;
            wheels[c].popFront;
            c = d[0];
        }
    }
}

void show(string group, NamedWheel n) {
    writeln("Intersecting Number Wheel group:\n  ", group);
    writeln("  Generates:\n    ", n.take(20).join(" "), " ...\n");
}

void group1() {
    auto a = Wheel("1", "2", "3");
    show("A: 1 2 3", NamedWheel('A', a));
}

void group2() {
    auto a = Wheel("1", "B", "2");
    auto b = Wheel("3", "4");

    auto n = NamedWheel('A', a);
    n.add('B', b);

    show("A: 1 B 2; B: 3 4", n);
}

void group3() {
    auto a = Wheel("1", "D", "D");
    auto d = Wheel("6", "7", "8");

    auto n = NamedWheel('A', a);
    n.add('D', d);

    show("A: 1 D D; D: 6 7 8", n);
}

void group4() {
    auto a = Wheel("1", "B", "C");
    auto b = Wheel("3", "4");
    auto c = Wheel("5", "B");

    auto n = NamedWheel('A', a);
    n.add('B', b);
    n.add('C', c);

    show("A: 1 B C; B: 3 4; C: 5 B", n);
}

void main() {
    group1();
    group2();
    group3();
    group4();
}
