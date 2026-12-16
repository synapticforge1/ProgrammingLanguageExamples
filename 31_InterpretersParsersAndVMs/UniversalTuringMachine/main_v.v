// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Universal Turing machine, in V.
// A general TM simulator: a machine description (states, symbols,
// blank, initial and terminating states, and rules mapping
// state+symbol to write/move/next-state) is compiled to indexed
// tables and executed on a growable tape. Moves are left, right
// and stay. Here every step prints the state and the visited part of the tape,
// and the machines are the incrementer, the three-state busy beaver and the sorting test.
struct TMRule {
	write int
	move  int // -1 left, 0 stay, 1 right
	next  int
}

struct TMSpec {
	states      []string
	symbols     []string
	blank       string
	initial     string
	terminating []string
	// rules[state][symbol] = "write,move,next"
	rules [][]string
}

fn state_index(spec TMSpec, name string) int {
	for i, s in spec.states {
		if s == name {
			return i
		}
	}
	return -1
}

fn symbol_index(spec TMSpec, name string) int {
	for i, s in spec.symbols {
		if s == name {
			return i
		}
	}
	return -1
}

fn tape_line(spec TMSpec, tape []int, lo int, hi int, head int, state int) string {
	mut s := '${spec.states[state]} \t '
	for i in lo .. hi + 1 {
		if i == head {
			s += '[${spec.symbols[tape[i]]}] '
		} else {
			s += '${spec.symbols[tape[i]]} '
		}
	}
	return s
}

fn run_tm(spec TMSpec, input []string) {
	ns := spec.states.len
	ny := spec.symbols.len
	mut table := [][][]int{}
	for _ in 0 .. ns {
		mut row := [][]int{}
		for _ in 0 .. ny {
			row << []int{}
		}
		table << row
	}
	for si, row in spec.rules {
		for yi, cell in row {
			if cell == '' {
				continue
			}
			parts := cell.split(',')
			move := match parts[1] {
				'left' { -1 }
				'right' { 1 }
				else { 0 }
			}
			table[si][yi] = [symbol_index(spec, parts[0]), move, state_index(spec, parts[2])]
		}
	}
	mut is_term := []bool{len: ns}
	for t in spec.terminating {
		is_term[state_index(spec, t)] = true
	}
	blank := symbol_index(spec, spec.blank)
	mut tape := []int{len: 1024, init: blank}
	mut head := 512
	mut lo := head
	mut hi := head
	for i, sym in input {
		tape[head + i] = symbol_index(spec, sym)
		hi = head + i
	}
	mut state := state_index(spec, spec.initial)
	for !is_term[state] {
		println(tape_line(spec, tape, lo, hi, head, state))
		rule := table[state][tape[head]]
		tape[head] = rule[0]
		head += rule[1]
		state = rule[2]
		if head < 0 || head >= tape.len {
			mut bigger := []int{len: tape.len * 2, init: blank}
			offset := tape.len / 2
			for i, v in tape {
				bigger[offset + i] = v
			}
			head += offset
			lo += offset
			hi += offset
			tape = bigger.clone()
		}
		if head < lo {
			lo = head
		}
		if head > hi {
			hi = head
		}
	}
	println(tape_line(spec, tape, lo, hi, head, state))
}

fn main() {
	// rules rows are per state, columns per symbol in the order
	// given by the symbols list
	println('incr machine\n')
	inc2 := TMSpec{
		states:      ['q0', 'qf']
		symbols:     ['B', '1']
		blank:       'B'
		initial:     'q0'
		terminating: ['qf']
		rules:       [['1,stay,qf', '1,right,q0'], ['', '']]
	}
	run_tm(inc2, ['1', '1', '1'])

	println('\nbusy beaver\n')
	bb3 := TMSpec{
		states:      ['a', 'b', 'c', 'halt']
		symbols:     ['0', '1']
		blank:       '0'
		initial:     'a'
		terminating: ['halt']
		rules:       [['1,right,b', '1,left,c'], ['1,left,a', '1,right,b'],
			['1,left,b', '1,stay,halt'], ['', '']]
	}
	run_tm(bb3, []string{})

	println('\nsorting test\n')
	sorting := TMSpec{
		states:      ['A', 'B', 'C', 'D', 'E', 'STOP']
		symbols:     ['0', '1', '2', '3']
		blank:       '0'
		initial:     'A'
		terminating: ['STOP']
		rules:       [['0,left,E', '1,right,A', '3,right,B', ''],
			['0,left,C', '1,right,B', '2,right,B', ''],
			['', '2,left,D', '2,left,C', '2,left,E'],
			['', '1,left,D', '2,left,D', '1,right,A'],
			['0,right,STOP', '1,left,E', '', ''],
			['', '', '', '']]
	}
	run_tm(sorting, '2 2 2 1 2 2 1 2 1 2 1 2 1 2'.split(' '))
}
