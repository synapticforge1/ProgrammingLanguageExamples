// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Existing C version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given. Also: the stack gets data_size + 1000 slots (it overflowed the heap with 2) and MOD computes the remainder (it divided).
// Changed (D99): wrong code, data, string and stack addresses, a division by zero and an incomplete line end with an error message (they crashed). Also: the stack starts after the variables (with two or more it overwrote them), a backslash before any other character is kept (the program hung), and DIV divides integers (a float loses digits).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>

#define FETCH 0
#define STORE 1
#define PUSH 2
#define ADD 3
#define SUB 4
#define MUL 5
#define DIV 6
#define MOD 7
#define LT 8
#define GT 9
#define LE 10
#define GE 11
#define EQ 12
#define NE 13
#define AND 14
#define OR 15
#define NEG 16
#define NOT 17
#define JMP 18
#define JZ 19
#define PRTC 20
#define PRTS 21
#define PRTI 22
#define HALT 23

typedef struct {
    char *key;
    int value;
} CodeMap;

CodeMap code_map[] = {
    {"fetch", FETCH},
    {"store", STORE},
    {"push", PUSH},
    {"add", ADD},
    {"sub", SUB},
    {"mul", MUL},
    {"div", DIV},
    {"mod", MOD},
    {"lt", LT},
    {"gt", GT},
    {"le", LE},
    {"ge", GE},
    {"eq", EQ},
    {"ne", NE},
    {"and", AND},
    {"or", OR},
    {"not", NOT},
    {"neg", NEG},
    {"jmp", JMP},
    {"jz", JZ},
    {"prtc", PRTC},
    {"prts", PRTS},
    {"prti", PRTI},
    {"halt", HALT}
};

FILE *input_file = NULL;
unsigned char *code = NULL;
char **string_pool = NULL;
int code_size = 0;
int string_pool_size = 0;
const int word_size = 4;
const int max_size = 1000000;   // the most variables or strings a program may ask for

void error(const char *msg) {
    fprintf(stderr, "%s\n", msg);
    exit(1);
}

void emit_byte(unsigned char x) {
    code = realloc(code, code_size + 1);
    code[code_size++] = x;
}

void emit_word(int x) {
    for (int i = 0; i < word_size; i++) {
        emit_byte((x >> (i * 8)) & 0xFF);
    }
}

int bytes_to_int(unsigned char *bstr) {
    int n;
    memcpy(&n, bstr, sizeof n);   // the bytes need not be aligned
    return n;
}

// The operand at pc, which must lie inside the code.
int operand(int pc) {
    if (pc > code_size - word_size) error("code ends in an instruction");
    return bytes_to_int(&code[pc]);
}

int divide(int a, int b, bool want_remainder) {
    if (b == 0) error("division by zero");
    if (b == -1) return want_remainder ? 0 : (int)(0u - (unsigned)a);   // INT_MIN / -1 does not fit an int
    return want_remainder ? a % b : a / b;
}

// How many values an instruction takes from the stack.
int takes(int op) {
    if (op >= ADD && op <= OR) return 2;
    return op == FETCH || op == PUSH || op == JMP || op == HALT ? 0 : 1;
}

void run_vm(int data_size) {
    int stack_end = data_size + 1000;
    int *stack = calloc(stack_end, sizeof(int));
    if (!stack) error("out of memory");
    int pc = 0;
    int sp = data_size;   // the variables are below it
    int n;

    while (1) {
        if (pc < 0 || pc >= code_size) error("jump outside the code");
        unsigned char op = code[pc++];
        if (sp - takes(op) < data_size) error("stack is empty");
        if (sp + 1 >= stack_end) error("stack is full");

        switch (op) {
            case FETCH:
                n = operand(pc);
                if (n < 0 || n >= data_size) error("no such variable");
                stack[++sp] = stack[n];
                pc += word_size;
                break;
            case STORE:
                n = operand(pc);
                if (n < 0 || n >= data_size) error("no such variable");
                stack[n] = stack[sp--];
                pc += word_size;
                break;
            case PUSH:
                stack[++sp] = operand(pc);
                pc += word_size;
                break;
            case ADD: stack[sp-1] += stack[sp]; sp--; break;
            case SUB: stack[sp-1] -= stack[sp]; sp--; break;
            case MUL: stack[sp-1] *= stack[sp]; sp--; break;
            case DIV: stack[sp-1] = divide(stack[sp-1], stack[sp], false); sp--; break;
            case MOD: stack[sp-1] = divide(stack[sp-1], stack[sp], true); sp--; break;
            case LT: stack[sp-1] = stack[sp-1] < stack[sp]; sp--; break;
            case GT: stack[sp-1] = stack[sp-1] > stack[sp]; sp--; break;
            case LE: stack[sp-1] = stack[sp-1] <= stack[sp]; sp--; break;
            case GE: stack[sp-1] = stack[sp-1] >= stack[sp]; sp--; break;
            case EQ: stack[sp-1] = stack[sp-1] == stack[sp]; sp--; break;
            case NE: stack[sp-1] = stack[sp-1] != stack[sp]; sp--; break;
            case AND: stack[sp-1] = stack[sp-1] && stack[sp]; sp--; break;
            case OR: stack[sp-1] = stack[sp-1] || stack[sp]; sp--; break;
            case NEG: stack[sp] = -stack[sp]; break;
            case NOT: stack[sp] = !stack[sp]; break;
            case JMP:
                pc = (int)((unsigned)pc + (unsigned)operand(pc));
                break;
            case JZ:
                if (stack[sp--]) {
                    pc += word_size;
                } else {
                    pc = (int)((unsigned)pc + (unsigned)operand(pc));
                }
                break;
            case PRTC: printf("%c", stack[sp--]); break;
            case PRTS:
                n = stack[sp--];
                if (n < 0 || n >= string_pool_size) error("no such string");
                printf("%s", string_pool[n]);
                break;
            case PRTI: printf("%d", stack[sp--]); break;
            case HALT: free(stack); return;
        }
    }
}

char* str_trans(const char* srce) {
    char* dest = malloc(strlen(srce) + 1);
    int i = 0, j = 0;

    while (srce[i]) {
        if (srce[i] == '\\' && srce[i+1]) {
            if (srce[i+1] == 'n') {
                dest[j++] = '\n';
                i += 2;
            } else if (srce[i+1] == '\\') {
                dest[j++] = '\\';
                i += 2;
            } else {
                dest[j++] = srce[i++];
            }
        } else {
            dest[j++] = srce[i++];
        }
    }
    dest[j] = '\0';
    return dest;
}

int load_code() {
    char line[1024];
    if (!fgets(line, sizeof(line), input_file)) {
        error("empty line");
    }

    int data_size, n_strings;
    if (sscanf(line, "%*s %d %*s %d", &data_size, &n_strings) != 2 || data_size < 0 || data_size > max_size
        || n_strings < 0 || n_strings > max_size) {
        error("wrong first line");
    }

    string_pool = malloc((n_strings + 1) * sizeof(char*));
    if (!string_pool) error("out of memory");
    string_pool_size = n_strings;
    for (int i = 0; i < n_strings; i++) {
        if (!fgets(line, sizeof(line), input_file)) error("a string is missing");
        line[strcspn(line, "\n")] = 0;
        size_t len = strlen(line);
        if (len < 2 || line[0] != '"' || line[len - 1] != '"') error("a string is too long or not in quotes");
        line[len - 1] = 0;   // Remove the closing quote
        string_pool[i] = str_trans(line + 1);  // Skip the opening quote
    }

    while (fgets(line, sizeof(line), input_file)) {
        int offset;
        char instr[10];
        if (sscanf(line, "%d %9s", &offset, instr) != 2) error("incomplete instruction");

        int opcode = -1;
        for (size_t i = 0; i < sizeof(code_map)/sizeof(CodeMap); i++) {
            if (strcmp(code_map[i].key, instr) == 0) {
                opcode = code_map[i].value;
                break;
            }
        }

        if (opcode == -1) {
            char error_msg[100];
            snprintf(error_msg, sizeof(error_msg), "Unknown instruction %s at %d", instr, offset);
            error(error_msg);
        }

        emit_byte(opcode);

        if (opcode == JMP || opcode == JZ) {
            int p;
            if (sscanf(line, "%*d %*s %*s %d", &p) != 1) error("incomplete instruction");
            emit_word((int)((unsigned)p - ((unsigned)offset + 1)));
        } else if (opcode == PUSH) {
            int value;
            if (sscanf(line, "%*d %*s %d", &value) != 1) error("incomplete instruction");
            emit_word(value);
        } else if (opcode == FETCH || opcode == STORE) {
            int value;
            if (sscanf(line, "%*d %*s [%d]", &value) != 1) error("incomplete instruction");
            emit_word(value);
        }
    }

    return data_size;
}

int main(int argc, char *argv[]) {
    const char *name = argc > 1 ? argv[1] : "rsc/input.txt";
    {
        input_file = fopen(name, "r");
        if (!input_file) {
            char error_msg[100];
            snprintf(error_msg, sizeof(error_msg), "Can't open %s", name);
            error(error_msg);
        }
    }

    int data_size = load_code();
    run_vm(data_size);

    if (input_file != stdin) {
        fclose(input_file);
    }
    free(code);
    for (int i = 0; i < string_pool_size; i++) {
        free(string_pool[i]);
    }
    free(string_pool);

    return 0;
}

