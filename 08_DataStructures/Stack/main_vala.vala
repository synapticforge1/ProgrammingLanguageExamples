// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Stack : Object {
    private int[] items = {};
    private int len = 0;

    public void push(int x) {
        if (len == items.length) {
            items.resize(len == 0 ? 1 : len * 2);
        }
        items[len++] = x;
    }

    public int pop() {
        return items[--len];
    }

    public bool empty() {
        return len == 0;
    }
}

string tf(bool b) {
    return b ? "true" : "false";
}

void main() {
    var s = new Stack();
    print("empty: %s\n", tf(s.empty()));
    for (int i = 1; i <= 3; i++) {
        s.push(i);
        print("push %d\n", i);
    }
    print("empty: %s\n", tf(s.empty()));
    while (!s.empty()) {
        print("pop %d\n", s.pop());
    }
    print("empty: %s\n", tf(s.empty()));
}
