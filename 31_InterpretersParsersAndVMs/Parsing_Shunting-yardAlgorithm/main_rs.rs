// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for current Rust (`..=` ranges) and the shared output. See ATTRIBUTION.md.
#![allow(dead_code)]

type Number = f64;

#[derive(Debug, Copy, Clone, PartialEq)]
struct Operator {
    token: char,
    operation: fn(Number, Number) -> Number,
    precedence: u8,
    is_left_associative: bool,
}

#[derive(Debug, Clone, PartialEq)]
enum Token {
    Digit(Number),
    Operator(Operator),
    LeftParen,
    RightParen,
}

impl Operator {
    fn new_token(
        token: char,
        precedence: u8,
        is_left_associative: bool,
        operation: fn(Number, Number) -> Number,
    ) -> Token {
        Token::Operator(Operator {
            token: token,
            operation: operation,
            precedence: precedence,
            is_left_associative,
        })
    }

    fn apply(&self, x: Number, y: Number) -> Number {
        (self.operation)(x, y)
    }
}

trait Stack<T> {
    fn top(&self) -> Option<T>;
}

impl<T: Clone> Stack<T> for Vec<T> {
    fn top(&self) -> Option<T> {
        if self.is_empty() {
            return None;
        }
        self.last().cloned()
    }
}
fn lex_token(input: char) -> Result<Token, char> {
    let ret = match input {
        '0'..='9' => Token::Digit(input.to_digit(10).unwrap() as Number),
        '+' => Operator::new_token('+', 1, true, |x, y| x + y),
        '-' => Operator::new_token('-', 1, true, |x, y| x - y),
        '*' => Operator::new_token('*', 2, true, |x, y| x * y),
        '/' => Operator::new_token('/', 2, true, |x, y| x / y),
        '^' => Operator::new_token('^', 3, false, |x, y| x.powf(y)),
        '(' => Token::LeftParen,
        ')' => Token::RightParen,
        _ => return Err(input),
    };
    Ok(ret)
}

fn lex(input: String) -> Result<Vec<Token>, char> {
    input
        .chars()
        .filter(|c| !c.is_whitespace())
        .map(lex_token)
        .collect()
}

// Text of a token, as it is shown in the table.
fn show(token: &Token) -> String {
    match token {
        Token::Digit(n) => format!("{}", n),
        Token::Operator(op) => op.token.to_string(),
        Token::LeftParen => "(".to_string(),
        Token::RightParen => ")".to_string(),
    }
}

fn show_all(tokens: &[Token]) -> String {
    tokens.iter().map(show).collect::<Vec<_>>().join(" ")
}

// The steps: token, action, RPN output, operator stack, notes.
type Table = Vec<[String; 5]>;

fn row(table: &mut Table, v: &str, action: &str, note: &str, output: &[Token], operators: &[Token]) {
    table.push([
        v.to_string(),
        action.to_string(),
        show_all(output),
        show_all(operators),
        note.to_string(),
    ]);
}

fn tilt_until(
    operators: &mut Vec<Token>,
    output: &mut Vec<Token>,
    stop: Token,
    table: &mut Table,
    v: &mut String,
    note: &mut String,
) -> bool {
    while let Some(token) = operators.pop() {
        if token == stop {
            return true;
        }
        output.push(token);
        row(table, v, "(Pop op)", note, output, operators);
        v.clear();
        note.clear();
    }
    false
}

fn shunting_yard(tokens: Vec<Token>, table: &mut Table) -> Result<Vec<Token>, String> {
    let mut output: Vec<Token> = Vec::new();
    let mut operators: Vec<Token> = Vec::new();

    for token in tokens {
        let mut v = show(&token);
        match token {
            Token::Digit(_) => {
                output.push(token);
                row(table, &v, "Add number to output", "", &output, &operators);
            }
            Token::LeftParen => {
                operators.push(token);
                row(table, &v, "Push op token to stack", "", &output, &operators);
            }
            Token::Operator(operator) => {
                let mut note = String::from("Pop ops from stack to output");
                while let Some(top) = operators.top() {
                    match top {
                        Token::LeftParen => break,
                        Token::Operator(top_op) => {
                            let p = top_op.precedence;
                            let q = operator.precedence;
                            if (p > q) || (p == q && operator.is_left_associative) {
                                output.push(operators.pop().unwrap());
                                row(table, &v, "(Pop op)", &note, &output, &operators);
                                v.clear();
                                note.clear();
                            } else {
                                break;
                            }
                        }
                        _ => unreachable!("{:?} must not be on operator stack", token),
                    }
                }
                operators.push(token);
                row(table, &v, "Push op token to stack", "", &output, &operators);
            }
            Token::RightParen => {
                let mut note = String::from("Pop ops from stack to output");
                if !tilt_until(&mut operators, &mut output, Token::LeftParen, table, &mut v, &mut note) {
                    return Err(String::from("Mismatched ')'"));
                }
                row(table, &v, "(Pop & discard \"(\")", &note, &output, &operators);
                row(table, &v, "Discard \")\"", "", &output, &operators);
            }
        }
    }

    let mut v = String::new();
    let mut note = String::from("Drain stack to output");
    if tilt_until(&mut operators, &mut output, Token::LeftParen, table, &mut v, &mut note) {
        return Err(String::from("Mismatched '('"));
    }

    assert!(operators.is_empty());
    Ok(output)
}

fn calculate(postfix_tokens: Vec<Token>) -> Result<Number, String> {
    let mut stack = Vec::new();

    for token in postfix_tokens {
        match token {
            Token::Digit(number) => stack.push(number),
            Token::Operator(operator) => {
                if let Some(y) = stack.pop() {
                    if let Some(x) = stack.pop() {
                        stack.push(operator.apply(x, y));
                        continue;
                    }
                }
                return Err(format!("Missing operand for operator '{}'", operator.token));
            }
            _ => unreachable!("Unexpected token {:?} during calculation", token),
        }
    }

    assert!(stack.len() == 1);
    Ok(stack.pop().unwrap())
}

fn run(input: String, table: &mut Table) -> Result<Vec<Token>, String> {
    let tokens = match lex(input) {
        Ok(tokens) => tokens,
        Err(c) => return Err(format!("Invalid character: {}", c)),
    };
    shunting_yard(tokens, table)
}

fn main() {
    let infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
    println!("For infix expression: '{}'\n", infix);
    let mut table: Table = vec![[
        "TOKEN".to_string(),
        "ACTION".to_string(),
        "RPN OUTPUT".to_string(),
        "OP STACK".to_string(),
        "NOTES".to_string(),
    ]];
    let rpn = show_all(&run(infix.to_string(), &mut table).unwrap());
    let widths: Vec<usize> = (0..5)
        .map(|i| table.iter().map(|r| r[i].len()).max().unwrap())
        .collect();
    let head: Vec<String> = table[0]
        .iter()
        .enumerate()
        .map(|(i, c)| {
            let pad = widths[i] - c.len();
            format!("{}{}{}", " ".repeat(pad / 2), c, " ".repeat(pad - pad / 2))
        })
        .collect();
    println!("{}", head.join(" "));
    for r in &table[1..] {
        let cells: Vec<String> = r
            .iter()
            .enumerate()
            .map(|(i, c)| format!("{:<w$}", c, w = widths[i]))
            .collect();
        println!("{}", cells.join(" "));
    }
    println!("\n The final output RPN is: '{}'", rpn);
}
