// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Cell {
    public int value;
    public Cell(int v) { value = v; }
}

// A class holds the array that the alias shares (assigning a Vala array copies it)
class Box {
    public int[] items;
    public Box(int[] i) { items = i; }
}

[CCode (has_target = false)]
delegate void Printer(string s);

void foo(string s) {
    print("%s\n", s);
}

string join(int[] v) {
    return "%d %d %d".printf(v[0], v[1], v[2]);
}

void main() {
    var d = new Cell(10);
    print("%d\n", d.value);

    Printer[] b = { foo }; // a delegate in an array
    b[0]("foo");

    int v = 3;
    int* pointer = &v;
    print("var = %d, *pointer = %d\n", v, *pointer);
    *pointer = 42;
    print("after *pointer = 42: var = %d\n", v);
    int other = 7;
    pointer = &other;
    print("pointer rebound to other: *pointer = %d\n", *pointer);

    int[] array = { 1, 2, 3, 7 };
    int* p = (int*) array;
    print("element 4 through an array pointer: %d\n", p[3]);

    var x = new Cell(0);
    var alias = x;
    x.value = 5;
    print("alias of an object sees the change: %d\n", alias.value);

    var arr = new Box({ 1, 2, 3 });
    var same = arr;
    arr.items[0] = 99;
    int[] copy = arr.items;
    arr.items[1] = 77;
    print("arr = %s, alias = %s, copy = %s\n", join(arr.items), join(same.items), join(copy));

    pointer = null;
    print("pointer is null: %s\n", (pointer == null).to_string());
}
