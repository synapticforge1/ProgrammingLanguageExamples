// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;
import libc;

const int FETCH = 0;
const int STORE = 1;
const int PUSH = 2;
const int ADD = 3;
const int SUB = 4;
const int MUL = 5;
const int DIV = 6;
const int MOD = 7;
const int LT = 8;
const int GT = 9;
const int LE = 10;
const int GE = 11;
const int EQ = 12;
const int NE = 13;
const int AND = 14;
const int OR = 15;
const int NEG = 16;
const int NOT = 17;
const int JMP = 18;
const int JZ = 19;
const int PRTC = 20;
const int PRTS = 21;
const int PRTI = 22;
const int HALT = 23;
const int WORD_SIZE = 4;

String[24] names = {
    "fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
    "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt"
};

List{char} code;
List{String} string_pool;
DString outbuf;

fn void fail(String msg)
{
    io::printfn("%s", msg);
    io::stdout().flush()!!;
    libc::exit(1);
}

fn int b2i(bool b) => b ? 1 : 0;

fn void emit_word(int x)
{
    uint u = (uint)x;
    for (int i = 0; i < 4; i++)
    {
        code.push((char)((u >> (8 * i)) & 0xff));
    }
}

fn int bytes_to_int(int pc)
{
    uint v = (uint)code[(usz)pc] | ((uint)code[(usz)(pc + 1)] << 8) | ((uint)code[(usz)(pc + 2)] << 16) | ((uint)code[(usz)(pc + 3)] << 24);
    return (int)v;
}

fn void run_vm(int data_size)
{
    int[] stack = mem::new_array(int, (usz)(data_size + 1000));
    int sp = data_size + 1;   // the data sit at the bottom of the stack, as in main_py
    int pc = 0;
    while (true)
    {
        int op = (int)code[(usz)pc];
        pc++;
        switch (op)
        {
            case FETCH:
                stack[(usz)sp] = stack[(usz)bytes_to_int(pc)];
                sp++;
                pc += WORD_SIZE;
            case STORE:
                sp--;
                stack[(usz)bytes_to_int(pc)] = stack[(usz)sp];
                pc += WORD_SIZE;
            case PUSH:
                stack[(usz)sp] = bytes_to_int(pc);
                sp++;
                pc += WORD_SIZE;
            case ADD: stack[(usz)(sp - 2)] = stack[(usz)(sp - 2)] + stack[(usz)(sp - 1)]; sp--;
            case SUB: stack[(usz)(sp - 2)] = stack[(usz)(sp - 2)] - stack[(usz)(sp - 1)]; sp--;
            case MUL: stack[(usz)(sp - 2)] = stack[(usz)(sp - 2)] * stack[(usz)(sp - 1)]; sp--;
            // use C like division semantics
            case DIV: stack[(usz)(sp - 2)] = stack[(usz)(sp - 2)] / stack[(usz)(sp - 1)]; sp--;
            case MOD: stack[(usz)(sp - 2)] = stack[(usz)(sp - 2)] % stack[(usz)(sp - 1)]; sp--;
            case LT: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] < stack[(usz)(sp - 1)]); sp--;
            case GT: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] > stack[(usz)(sp - 1)]); sp--;
            case LE: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] <= stack[(usz)(sp - 1)]); sp--;
            case GE: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] >= stack[(usz)(sp - 1)]); sp--;
            case EQ: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] == stack[(usz)(sp - 1)]); sp--;
            case NE: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] != stack[(usz)(sp - 1)]); sp--;
            case AND: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] != 0 && stack[(usz)(sp - 1)] != 0); sp--;
            case OR: stack[(usz)(sp - 2)] = b2i(stack[(usz)(sp - 2)] != 0 || stack[(usz)(sp - 1)] != 0); sp--;
            case NEG: stack[(usz)(sp - 1)] = -stack[(usz)(sp - 1)];
            case NOT: stack[(usz)(sp - 1)] = b2i(stack[(usz)(sp - 1)] == 0);
            case JMP: pc += bytes_to_int(pc);
            case JZ:
                sp--;
                if (stack[(usz)sp] != 0)
                {
                    pc += WORD_SIZE;
                }
                else
                {
                    pc += bytes_to_int(pc);
                }
            case PRTC:
                sp--;
                outbuf.append_char((char)stack[(usz)sp]);
            case PRTS:
                sp--;
                outbuf.append(string_pool[stack[(usz)sp]]);
            case PRTI:
                sp--;
                outbuf.appendf("%d", stack[(usz)sp]);
            case HALT: return;
            default: break;
        }
    }
}

fn String str_trans(String st)
{
    DString sb;
    sb.tinit();
    for (usz i = 0; i < st.len; i++)
    {
        if (st[i] == '\\' && i + 1 < st.len && st[i + 1] == 'n')
        {
            sb.append_char('\n');
            i++;
        }
        else if (st[i] == '\\' && i + 1 < st.len && st[i + 1] == '\\')
        {
            sb.append_char('\\');
            i++;
        }
        else
        {
            sb.append_char(st[i]);
        }
    }
    return sb.copy_str(mem);
}

fn bool is_space(char c) => c == ' ' || c == '\t' || c == '\r';

// the whitespace-separated fields of a line
fn List{String} fields(String line)
{
    List{String} result;
    result.tinit();
    usz i = 0;
    while (i < line.len)
    {
        while (i < line.len && is_space(line[i])) i++;
        if (i >= line.len) break;
        usz start = i;
        while (i < line.len && !is_space(line[i])) i++;
        result.push(line[start:i - start]);
    }
    return result;
}

// the integer in text such as "12", "-51", "[0]" or "(43)"
fn int parse_int(String s)
{
    bool neg = false;
    int v = 0;
    foreach (c : s)
    {
        if (c == '-')
        {
            neg = true;
        }
        else if (c >= '0' && c <= '9')
        {
            v = v * 10 + (int)(c - '0');
        }
    }
    return neg ? -v : v;
}

fn int load_code(String text)
{
    String[] lines = text.tsplit("\n");
    usz ln = 0;
    String first = lines[ln++];
    if (first.len == 0) fail("empty line");
    List{String} line_list = fields(first);
    int data_size = parse_int(line_list[1]);
    int n_strings = parse_int(line_list[3]);

    for (int i = 0; i < n_strings; i++)
    {
        String l = lines[ln++].trim().trim("\"");
        string_pool.push(str_trans(l));
    }

    for (; ln < lines.len; ln++)
    {
        List{String} parts = fields(lines[ln]);
        if (parts.len() == 0) continue;
        int offset = parse_int(parts[0]);
        String instr = parts[1];
        int opcode = -1;
        for (int k = 0; k < 24; k++)
        {
            if (names[k] == instr)
            {
                opcode = k;
                break;
            }
        }
        if (opcode < 0) fail("Unknown instruction");
        code.push((char)opcode);
        if (opcode == JMP || opcode == JZ)
        {
            int p = parse_int(parts[3]);
            emit_word(p - (offset + 1));
        }
        else if (opcode == PUSH)
        {
            emit_word(parse_int(parts[2]));
        }
        else if (opcode == FETCH || opcode == STORE)
        {
            emit_word(parse_int(parts[2]));
        }
    }
    return data_size;
}

fn int main(String[] args)
{
    String name = args.len > 1 ? args[1] : "rsc/input.txt";
    char[]? raw = file::load_temp(name);
    if (catch raw)
    {
        fail("Can't open input");
        return 1;
    }
    outbuf.tinit();
    int data_size = load_code((String)raw);
    run_vm(data_size);
    io::print(outbuf.str_view());
    return 0;
}
