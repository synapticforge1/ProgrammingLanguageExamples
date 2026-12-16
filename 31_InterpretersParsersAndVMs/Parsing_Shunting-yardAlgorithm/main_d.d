// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
import std.container;
import std.stdio;

// the steps: token, action, RPN output, operator stack, notes
string[][] table = [["TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"]];

void main() {
    import std.algorithm : max, reverse;
    import std.array : replicate;
    import std.string : strip;

    string infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
    writeln("For infix expression: '", infix, "'\n");
    string rpn = infixToPostfix(infix);
    size_t[5] widths;
    foreach (r; table)
        foreach (i, c; r)
            widths[i] = max(widths[i], c.length);
    string line;
    foreach (i, c; table[0]) {
        size_t pad = widths[i] - c.length;
        if (i > 0) line ~= " ";
        line ~= " ".replicate(pad / 2) ~ c ~ " ".replicate(pad - pad / 2);
    }
    writeln(line);
    foreach (r; table[1 .. $]) {
        line = "";
        foreach (i, c; r) {
            if (i > 0) line ~= " ";
            line ~= c ~ " ".replicate(widths[i] - c.length);
        }
        writeln(line);
    }
    writeln("\n The final output RPN is: '", rpn.strip, "'");
}

string infixToPostfix(string infix) {
    import std.array;
    import std.string : strip;

    /* To find out the precedence, we take the index of the
       token in the ops string and divide by 2 (rounding down).
       This will give us: 0, 0, 1, 1, 2 */
    immutable ops = ["+", "-", "/", "*", "^"];

    auto sb = appender!string;
    SList!int stack;

    void row(string v, string action, string note) {
        string[] st;
        foreach (x; stack[])
            st ~= x == -2 ? "(" : ops[x];
        string joined;
        foreach_reverse (i, s; st) {
            joined ~= s;
            if (i > 0) joined ~= " ";
        }
        table ~= [v, action, sb.data.strip, joined, note];
    }

    // split the input on whitespace
    foreach (token; infix.split) {
        if (token.empty) {
            continue;
        }

        int idx = ops.indexOf(token);

        // check for operator
        if (idx != -1) {
            string v = token, note = "Pop ops from stack to output";
            while (!stack.empty) {
                int prec2 = stack.peek / 2;
                int prec1 = idx / 2;
                if (prec2 > prec1 || (prec2 == prec1 && token != "^")) {
                    sb.put(ops[stack.pop]);
                    sb.put(' ');
                    row(v, "(Pop op)", note);
                    v = note = "";
                } else {
                    break;
                }
            }
            stack.push(idx);
            row(v, "Push op token to stack", "");
        } else if (token == "(") {
            stack.push(-2); // -2 stands for '('
            row(token, "Push op token to stack", "");
        } else if (token == ")") {
            string v = token, note = "Pop ops from stack to output";
            // until '(' on stack, pop operators.
            while (stack.peek != -2) {
                sb.put(ops[stack.pop]);
                sb.put(' ');
                row(v, "(Pop op)", note);
                v = note = "";
            }
            stack.pop();
            row(v, "(Pop & discard \"(\")", note);
            row(v, "Discard \")\"", "");
        } else {
            sb.put(token);
            sb.put(' ');
            row(token, "Add number to output", "");
        }
    }

    string drain = "Drain stack to output";
    while (!stack.empty) {
        sb.put(ops[stack.pop]);
        sb.put(' ');
        row("", "(Pop op)", drain);
        drain = "";
    }

    return sb.data;
}

// Find the first index of the specified value, or -1 if not found.
int indexOf(T)(const T[] a, const T v) {
    foreach(i,e; a) {
        if (e == v) {
            return cast(int)i;
        }
    }
    return -1;
}

// Convienience for adding a new element
void push(T)(ref SList!T s, T v) {
    s.insertFront(v);
}

// Convienience for accessing the top element
auto peek(T)(SList!T s) {
    return s.front;
}

// Convienience for removing and returning the top element
auto pop(T)(ref SList!T s) {
    auto v = s.front;
    s.removeFront;
    return v;
}
