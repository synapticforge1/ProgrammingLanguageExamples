// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
use std::collections::VecDeque;
use std::fmt::{Display, Formatter, Result};

fn run(tm: &mut TM) {
    loop {
        println!("{}", tm);
        if tm.is_done() {
            break;
        }
        tm.step();
    }
}

fn main() {
    println!("incr machine\n");
    let rules_si = vec!(
        Rule::new("q0", '1', '1', Direction::Right, "q0"),
        Rule::new("q0", 'B', '1', Direction::Stay, "qf")
    );
    let states_si = vec!("q0", "qf");
    let terminating_states_si = vec!("qf");
    let permissible_symbols_si = vec!('B', '1');
    let mut tm_si = TM::new(states_si, "q0", terminating_states_si, permissible_symbols_si, 'B', rules_si, "111");
    run(&mut tm_si);

    println!("\nbusy beaver\n");
    let rules_bb3 = vec!(
        Rule::new("a", '0', '1', Direction::Right, "b"),
        Rule::new("a", '1', '1', Direction::Left, "c"),
        Rule::new("b", '0', '1', Direction::Left, "a"),
        Rule::new("b", '1', '1', Direction::Right, "b"),
        Rule::new("c", '0', '1', Direction::Left, "b"),
        Rule::new("c", '1', '1', Direction::Stay, "halt"),
    );
    let states_bb3 = vec!("a", "b", "c", "halt");
    let terminating_states_bb3 = vec!("halt");
    let permissible_symbols_bb3 = vec!('0', '1');
    let mut tm_bb3 = TM::new(states_bb3 ,"a", terminating_states_bb3, permissible_symbols_bb3, '0', rules_bb3, "0");
    run(&mut tm_bb3);

    println!("\nsorting test\n");
    let rules_sort = vec!(
        Rule::new("A", '1', '1', Direction::Right, "A"),
        Rule::new("A", '2', '3', Direction::Right, "B"),
        Rule::new("A", '0', '0', Direction::Left, "E"),
        Rule::new("B", '1', '1', Direction::Right, "B"),
        Rule::new("B", '2', '2', Direction::Right, "B"),
        Rule::new("B", '0', '0', Direction::Left, "C"),
        Rule::new("C", '1', '2', Direction::Left, "D"),
        Rule::new("C", '2', '2', Direction::Left, "C"),
        Rule::new("C", '3', '2', Direction::Left, "E"),
        Rule::new("D", '1', '1', Direction::Left, "D"),
        Rule::new("D", '2', '2', Direction::Left, "D"),
        Rule::new("D", '3', '1', Direction::Right, "A"),
        Rule::new("E", '1', '1', Direction::Left, "E"),
        Rule::new("E", '0', '0', Direction::Right, "STOP"),
    );
    let states_sort = vec!("A", "B", "C", "D", "E", "STOP");
    let terminating_states_sort = vec!("STOP");
    let permissible_symbols_sort = vec!('0', '1', '2', '3');
    let mut tm_sort = TM::new(states_sort, "A", terminating_states_sort, permissible_symbols_sort, '0', rules_sort, "22212212121212");
    run(&mut tm_sort);
}

struct TM<'a> {
    state: &'a str,
    terminating_states: Vec<&'a str>,
    rules: Vec<Rule<'a>>,
    band: VecDeque<char>,
    head: usize,
    blank: char,
}

struct Rule<'a> {
    state: &'a str,
    read: char,
    write: char,
    dir: Direction,
    new_state: &'a str,
}

enum Direction{
    Left,
    Right,
    Stay,
}

impl<'a> TM<'a> {
    fn new(_states: Vec<&'a str>, initial_state: &'a str, terminating_states: Vec<&'a str>, _permissible_symbols: Vec<char>, blank: char, rules: Vec<Rule<'a>>, input: &str) -> Self {
        Self { state: initial_state, terminating_states, rules, band: input.chars().collect::<VecDeque<_>>(), head: 0, blank }
    }

    fn is_done(&self) -> bool {
        self.terminating_states.contains(&self.state)
    }

    fn step(&mut self) {
        let field = self.band.get(self.head).unwrap();
        let rule = self.rules.iter().find(|rule| rule.state == self.state && &rule.read == field).unwrap();
        let field = self.band.get_mut(self.head).unwrap();
        *field = rule.write;
        self.state = rule.new_state;
        match rule.dir {
            Direction::Left => {
                if self.head == 0 {
                    self.band.push_front(self.blank)
                } else {
                    self.head -= 1;
                }
            },
            Direction::Right => {
                if self.head == self.band.len() - 1 {
                    self.band.push_back(self.blank)
                }
                self.head += 1;
            },
            Direction::Stay => {},
        }
    }
}

impl<'a> Display for TM<'a> {
    fn fmt(&self, f: &mut Formatter<'_>) -> Result {
        let band = self.band.iter().enumerate().map(|(i, c)| {
            if i == self.head {
                format!("[{}] ", c)
            } else {
                format!("{} ", c)
            }
        }).fold(String::new(), |acc, val| acc + &val);
        write!(f, "{} \t {}", self.state, band)
    }
}

impl<'a> Rule<'a> {
    fn new(state: &'a str, read: char, write: char, dir: Direction, new_state: &'a str) -> Self {
        Self { state, read, write, dir, new_state }
    }
}
