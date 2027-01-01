// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
use std::env;
use std::fs;
use std::io::Write;

const FETCH: u8 = 0;
const STORE: u8 = 1;
const PUSH: u8 = 2;
const ADD: u8 = 3;
const SUB: u8 = 4;
const MUL: u8 = 5;
const DIV: u8 = 6;
const MOD: u8 = 7;
const LT: u8 = 8;
const GT: u8 = 9;
const LE: u8 = 10;
const GE: u8 = 11;
const EQ: u8 = 12;
const NE: u8 = 13;
const AND: u8 = 14;
const OR: u8 = 15;
const NEG: u8 = 16;
const NOT: u8 = 17;
const JMP: u8 = 18;
const JZ: u8 = 19;
const PRTC: u8 = 20;
const PRTS: u8 = 21;
const PRTI: u8 = 22;
const HALT: u8 = 23;

const CODE_MAP: [(&str, u8); 24] = [
    ("fetch", FETCH), ("store", STORE), ("push", PUSH), ("add", ADD), ("sub", SUB), ("mul", MUL),
    ("div", DIV), ("mod", MOD), ("lt", LT), ("gt", GT), ("le", LE), ("ge", GE), ("eq", EQ),
    ("ne", NE), ("and", AND), ("or", OR), ("not", NOT), ("neg", NEG), ("jmp", JMP), ("jz", JZ),
    ("prtc", PRTC), ("prts", PRTS), ("prti", PRTI), ("halt", HALT),
];

const WORD_SIZE: usize = 4;

fn error(msg: &str) -> ! {
    println!("{}", msg);
    std::process::exit(1);
}

fn emit_word(code: &mut Vec<u8>, x: i32) {
    code.extend_from_slice(&x.to_le_bytes());
}

fn bytes_to_int(code: &[u8], pc: usize) -> i32 {
    i32::from_le_bytes([code[pc], code[pc + 1], code[pc + 2], code[pc + 3]])
}

fn run_vm(code: &[u8], string_pool: &[String], data_size: usize, out: &mut Vec<u8>) {
    let mut stack: Vec<i32> = vec![0; data_size + 1];
    let mut pc: usize = 0;
    loop {
        let op = code[pc];
        pc += 1;
        let n = stack.len();
        match op {
            FETCH => {
                let v = stack[bytes_to_int(code, pc) as usize];
                stack.push(v);
                pc += WORD_SIZE;
            }
            STORE => {
                let v = stack.pop().unwrap();
                stack[bytes_to_int(code, pc) as usize] = v;
                pc += WORD_SIZE;
            }
            PUSH => {
                stack.push(bytes_to_int(code, pc));
                pc += WORD_SIZE;
            }
            ADD => { stack[n - 2] = stack[n - 2].wrapping_add(stack[n - 1]); stack.pop(); }
            SUB => { stack[n - 2] = stack[n - 2].wrapping_sub(stack[n - 1]); stack.pop(); }
            MUL => { stack[n - 2] = stack[n - 2].wrapping_mul(stack[n - 1]); stack.pop(); }
            // use C like division semantics
            DIV => { stack[n - 2] = ((stack[n - 2] as f64) / (stack[n - 1] as f64)) as i32; stack.pop(); }
            MOD => { stack[n - 2] = ((stack[n - 2] as f64) % (stack[n - 1] as f64)) as i32; stack.pop(); }
            LT => { stack[n - 2] = (stack[n - 2] < stack[n - 1]) as i32; stack.pop(); }
            GT => { stack[n - 2] = (stack[n - 2] > stack[n - 1]) as i32; stack.pop(); }
            LE => { stack[n - 2] = (stack[n - 2] <= stack[n - 1]) as i32; stack.pop(); }
            GE => { stack[n - 2] = (stack[n - 2] >= stack[n - 1]) as i32; stack.pop(); }
            EQ => { stack[n - 2] = (stack[n - 2] == stack[n - 1]) as i32; stack.pop(); }
            NE => { stack[n - 2] = (stack[n - 2] != stack[n - 1]) as i32; stack.pop(); }
            AND => { stack[n - 2] = (stack[n - 2] != 0 && stack[n - 1] != 0) as i32; stack.pop(); }
            OR => { stack[n - 2] = (stack[n - 2] != 0 || stack[n - 1] != 0) as i32; stack.pop(); }
            NEG => stack[n - 1] = -stack[n - 1],
            NOT => stack[n - 1] = (stack[n - 1] == 0) as i32,
            JMP => pc = (pc as i64 + bytes_to_int(code, pc) as i64) as usize,
            JZ => {
                if stack.pop().unwrap() != 0 {
                    pc += WORD_SIZE;
                } else {
                    pc = (pc as i64 + bytes_to_int(code, pc) as i64) as usize;
                }
            }
            PRTC => { out.push(stack.pop().unwrap() as u8); }
            PRTS => {
                let i = stack.pop().unwrap() as usize;
                out.extend_from_slice(string_pool[i].as_bytes());
            }
            PRTI => { let v = stack.pop().unwrap(); out.extend_from_slice(v.to_string().as_bytes()); }
            HALT => break,
            _ => error("Unknown opcode"),
        }
    }
}

fn str_trans(srce: &str) -> String {
    let b: Vec<char> = srce.chars().collect();
    let mut dest = String::new();
    let mut i = 0;
    while i < b.len() {
        if b[i] == '\\' && i + 1 < b.len() {
            if b[i + 1] == 'n' {
                dest.push('\n');
                i += 2;
            } else if b[i + 1] == '\\' {
                dest.push('\\');
                i += 2;
            } else {
                dest.push(b[i]);
                i += 1;
            }
        } else {
            dest.push(b[i]);
            i += 1;
        }
    }
    dest
}

fn load_code(text: &str, code: &mut Vec<u8>, string_pool: &mut Vec<String>) -> usize {
    let mut lines = text.lines();
    let line = match lines.next() {
        Some(l) => l,
        None => error("empty line"),
    };
    let line_list: Vec<&str> = line.split_whitespace().collect();
    let data_size: usize = line_list[1].parse().unwrap();
    let n_strings: usize = line_list[3].parse().unwrap();

    for _ in 0..n_strings {
        let l = lines.next().unwrap();
        string_pool.push(str_trans(l.trim_matches(|c| c == '"' || c == '\n')));
    }

    for line in lines {
        let line_list: Vec<&str> = line.split_whitespace().collect();
        if line_list.is_empty() {
            continue;
        }
        let offset: i32 = line_list[0].parse().unwrap();
        let instr = line_list[1];
        let opcode = match CODE_MAP.iter().find(|(k, _)| *k == instr) {
            Some((_, v)) => *v,
            None => error(&format!("Unknown instruction {} at {}", instr, offset)),
        };
        code.push(opcode);
        if opcode == JMP || opcode == JZ {
            let p: i32 = line_list[3].parse().unwrap();
            emit_word(code, p - (offset + 1));
        } else if opcode == PUSH {
            let value: i32 = line_list[2].parse().unwrap();
            emit_word(code, value);
        } else if opcode == FETCH || opcode == STORE {
            let value: i32 = line_list[2].trim_matches(|c| c == '[' || c == ']').parse().unwrap();
            emit_word(code, value);
        }
    }
    data_size
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let name = if args.len() > 1 { args[1].clone() } else { "rsc/input.txt".to_string() };
    let text = match fs::read_to_string(&name) {
        Ok(t) => t,
        Err(_) => error(&format!("Can't open {}", name)),
    };
    let mut code: Vec<u8> = Vec::new();
    let mut string_pool: Vec<String> = Vec::new();
    let data_size = load_code(&text, &mut code, &mut string_pool);
    let mut out: Vec<u8> = Vec::new();
    run_vm(&code, &string_pool, data_size, &mut out);
    std::io::stdout().write_all(&out).unwrap();
}
