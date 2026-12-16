// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no C3 solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Node
{
    char op;        // 'n' for a number leaf
    double value;
    int left;       // index into the node arena
    int right;
}

// The parser state: nodes live in an arena; nodestak holds indexes into it.
Node[64] nodes;
int nnodes = 0;
char[64] operstak;
int nops = 0;
int[64] nodestak;
int nstak = 0;
bool expect_value = true; // state1 (a value or open paren) versus state2 (an operator or close paren)

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
fn int stack_prec(char op)
{
    if (op == '(') return 0;
    if (op == '+' || op == '-') return 2;
    return 3;
}

// precedence an arriving operator reduces against (index 2 of main_py's tuple)
fn int arrive_prec(char op)
{
    if (op == '(') return 8;
    if (op == '+' || op == '-') return 2;
    return 3;
}

fn int add_node(Node n)
{
    nodes[nnodes] = n;
    nnodes++;
    return nnodes - 1;
}

fn void syntax_err(String c)
{
    io::printfn("parse error - near operator \"%s\"", c);
}

fn void redeuce(int precidence)
{
    while (nops > 0)
    {
        char tail_oper = operstak[nops - 1];
        if (stack_prec(tail_oper) < precidence) break;
        nops--;
        int vrgt = nodestak[nstak - 1];
        int vlft = nodestak[nstak - 2];
        nstak -= 2;
        nodestak[nstak] = add_node({ .op = tail_oper, .value = 0, .left = vlft, .right = vrgt });
        nstak++;
    }
}

fn void v(String val_strg)
{
    if (!expect_value)
    {
        syntax_err(val_strg);
        return;
    }
    double f = 0;
    foreach (ch : val_strg) f = f * 10 + (double)(ch - '0');
    nodestak[nstak] = add_node({ .op = 'n', .value = f, .left = 0, .right = 0 });
    nstak++;
    expect_value = false;
}

fn void o(String operchar)
{
    if (expect_value)
    {
        syntax_err(operchar);
        return;
    }
    redeuce(arrive_prec(operchar[0]));
    operstak[nops] = operchar[0];
    nops++;
    expect_value = true;
}

fn void po(String operchar)
{
    if (!expect_value)
    {
        syntax_err(operchar);
        return;
    }
    redeuce(arrive_prec(operchar[0]));
    operstak[nops] = operchar[0];
    nops++;
    expect_value = true;
}

fn void pc(String operchar)
{
    if (expect_value)
    {
        syntax_err(operchar);
        return;
    }
    redeuce(1);
    if (nops > 0)
    {
        nops--;     // pop off open parenthesis
    }
    else
    {
        io::printn("Error - no open parenthesis matches close parens.");
    }
    expect_value = false;
}

fn int end()
{
    redeuce(0);
    nstak--;
    return nodestak[nstak];
}

fn int lex(String exprssn)
{
    int bgn = -1;
    int cp = -1;
    foreach (i, c : exprssn)
    {
        cp += 1;
        if (c == '+' || c == '-' || c == '/' || c == '*' || c == '(' || c == ')')
        {
            if (bgn >= 0)
            {
                v(exprssn[bgn..cp - 1]);
                bgn = -1;
            }
            if (c == '(')
            {
                po(exprssn[i:1]);
            }
            else if (c == ')')
            {
                pc(exprssn[i:1]);
            }
            else
            {
                o(exprssn[i:1]);
            }
        }
        else if (c == ' ' || c == '\t')
        {
            if (bgn >= 0)
            {
                v(exprssn[bgn..cp - 1]);
                bgn = -1;
            }
        }
        else if (c >= '0' && c <= '9')
        {
            if (bgn < 0) bgn = cp;
        }
        else
        {
            io::printn("Invalid character in expression");
            if (bgn >= 0)
            {
                v(exprssn[bgn..cp - 1]);
                bgn = -1;
            }
        }
    }
    if (bgn >= 0)
    {
        v(exprssn[bgn..cp]);
        bgn = -1;
    }
    return end();
}

fn double eval(int idx)
{
    Node n = nodes[idx];
    if (n.op == 'n') return n.value;
    double a = eval(n.left);
    double b = eval(n.right);
    switch (n.op)
    {
        case '+': return a + b;
        case '-': return a - b;
        case '*': return a * b;
        default: return a / b;
    }
}

fn void main()
{
    String expr = "(1+3)*7";
    int ast_tree = lex(expr);
    double result = eval(ast_tree);
    if (result == (double)(long)result)
    {
        io::printfn("%s = %d", expr, (long)result);
    }
    else
    {
        io::printfn("%s = %s", expr, result);
    }
}
