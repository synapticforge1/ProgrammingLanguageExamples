// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Transliterated from main_kt.kt (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no named arguments and no variadic functions with a typed list: a delegate parameter, a default value and
// an int[] array stand in (Vala supports default values and the closures used here).
delegate int IntFn(int x);
delegate string StrFn(string y);

void fun1() { print("No arguments\n"); }

void fun2(int i) { print("One argument = %d\n", i); }

void fun3(int i, int j = 0) { print("One required argument = %d, one optional argument = %d\n", i, j); }

void fun4(int[] v) {
    var sb = new StringBuilder();
    for (int k = 0; k < v.length; k++) {
        if (k > 0) sb.append(", ");
        sb.append(v[k].to_string());
    }
    print("Variable number of arguments = [%s]\n", sb.str);
}

int fun5(int i) { return i * i; }

int fun6(int i, IntFn f) { return f(i); }

double fun7(int i) { return i / 2.0; }

StrFn fun8(string x) { return (y) => x + " " + y; }

void main() {
    fun1();                    // no arguments
    fun2(2);                   // fixed number of arguments, one here
    fun3(3);                   // optional argument, default value used here
    fun4({ 4, 5, 6 });         // variable number of arguments (an array)
    fun3(7, 8);                // no named arguments in Vala
    bool b = false;
    if (b) fun1(); else fun2(9);                   // statement context
    print("%d\n", 1 + fun6(4, fun5) + 3);          // first class context within an expression
    print("%d\n", fun5(5));                        // obtaining return value
    print("%d\n", (int) GLib.Math.round(2.6));     // built-in function
    fun1();                    // subroutine (void)
    print("%s\n", fun7(11).to_string());
    print("%s\n", fun8("Hello")("world"));         // partial application by closure
}
