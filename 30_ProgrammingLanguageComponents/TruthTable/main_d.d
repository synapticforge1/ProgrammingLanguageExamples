// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the Nullable gets a cast to int; the infix expressions are read from stdin with the shared prompt (an empty line or end of input ends the loop) and converted to the RC code's postfix form by toPostfix(), which is new; the table prints in the shared format (0 and 1, " : "); `in {} body {}` and `.expr` as a module global became plain code for current LDC.
import std.stdio, std.string, std.array, std.algorithm, std.typecons;

struct Var {
    const char name;
    bool val;
}
string expr;
Var[] vars;

bool pop(ref bool[] arr) pure nothrow {
    const last = arr.back;
    arr.popBack;
    return last;
}

enum isOperator = (in char c) pure => "&|!^".canFind(c);

enum varsCountUntil = (in char c) nothrow =>
    Nullable!(int, -1)(cast(int) .vars.map!(v => v.name).countUntil(c));

bool evalExp() {
    bool[] stack;

    foreach (immutable e; .expr) {
        if (e == 'T')
            stack ~= true;
        else if (e == 'F')
            stack ~= false;
        else if (!e.varsCountUntil.isNull)
            stack ~= .vars[e.varsCountUntil.get].val;
        else switch (e) {
            case '&':
                stack ~= stack.pop & stack.pop;
                break;
            case '|':
                stack ~= stack.pop | stack.pop;
                break;
            case '!':
                stack ~= !stack.pop;
                break;
            case '^':
                stack ~= stack.pop ^ stack.pop;
                break;
            default:
                throw new Exception("Non-conformant character '" ~
                                    e ~ "' in expression.");
        }
    }

    assert(stack.length == 1);
    return stack.back;
}

void setVariables(in size_t pos) {
    assert(pos <= .vars.length);
    if (pos == .vars.length)
        return writefln("%-(%s %) : %s",
                        .vars.map!(v => v.val ? "1" : "0"),
                        evalExp ? "1" : "0");

    .vars[pos].val = false;
    setVariables(pos + 1);
    .vars[pos].val = true;
    setVariables(pos + 1);
}

int prec(char c) {
    return c == '&' ? 3 : c == '^' ? 2 : 1;
}

// new: converts infix (& binds tighter than ^, ^ tighter than |) to the postfix text the RC code evaluates
string toPostfix(string src) {
    string output;
    char[] ops;
    foreach (c; src) {
        if (c == ' ') continue;
        if (c == '(') ops ~= c;
        else if (c == ')') {
            while (ops.length && ops[$ - 1] != '(') { output ~= ops[$ - 1]; ops.length--; }
            ops.length--;
        } else if (isOperator(c)) {
            while (ops.length && ops[$ - 1] != '(' && prec(ops[$ - 1]) >= prec(c)) { output ~= ops[$ - 1]; ops.length--; }
            ops ~= c;
        } else output ~= c;
    }
    while (ops.length) { output ~= ops[$ - 1]; ops.length--; }
    return output;
}

void main() {
    while (true) {
        write("\nBoolean expression: ");
        stdout.flush();
        const line = readln();
        if (line is null) break;
        const text = line.strip();
        if (text.length == 0) break;
        .expr = toPostfix(text);
        .vars = [];
        foreach (immutable e; expr)
            if (!e.isOperator && !"TF".canFind(e) &&
                e.varsCountUntil.isNull)
                .vars ~= Var(e);
        writeln();
        writefln("%-(%s %) : %s", .vars.map!(v => v.name), text);
        setVariables(0);
    }
    writeln("\nThank you");
}
