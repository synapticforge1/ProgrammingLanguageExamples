// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Vala has no API for the call stack (glib's backtrace output is addresses only), so by D73 each function pushes its own name on a stack that inner prints. See ATTRIBUTION.md.
string[] stack;

void push (string name) {
    stack += "at %s() in main_vala.vala".printf (name);
}

void pop () {
    stack.resize (stack.length - 1);
}

void inner () {
    push ("inner");
    for (int i = stack.length - 1; i >= 0; i--) {
        print ("%s\n", stack[i]);
    }
    pop ();
}

void middle () {
    push ("middle");
    inner ();
    pop ();
}

void outer () {
    push ("outer");
    middle ();
    pop ();
}

void main () {
    push ("main");
    outer ();
    pop ();
}
