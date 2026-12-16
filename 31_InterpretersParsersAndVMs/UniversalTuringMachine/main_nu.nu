# Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def run-utm [halt: string, start: string, blank: string, tape_in: list<string>, rule_lines: list<string>] {
    let rules = ($rule_lines | each {|l| $l | split row " " | where {|x| $x != ""} })
    mut tape = (if ($tape_in | is-empty) { [$blank] } else { $tape_in })
    mut pos = 0
    mut st = $start
    let tab = (char tab)
    loop {
        mut line = $"($st) ($tab) "
        for i in 0..<($tape | length) {
            let cell = ($tape | get $i)
            $line = (if $i == $pos { $"($line)[($cell)] " } else { $"($line)($cell) " })
        }
        print $line

        if $st == $halt { break }
        let cur = $st
        let sym = ($tape | get $pos)
        let found = ($rules | where {|r| ($r | get 0) == $cur and ($r | get 1) == $sym })
        if ($found | is-empty) { break }
        let rule = ($found | first)

        $tape = ($tape | update $pos ($rule | get 2))
        let dir = ($rule | get 3)
        if $dir == "left" {
            if $pos > 0 { $pos = $pos - 1 } else { $tape = ($tape | prepend $blank) }
        }
        if $dir == "right" {
            $pos = $pos + 1
            if $pos >= ($tape | length) { $tape = ($tape | append $blank) }
        }
        $st = ($rule | get 4)
    }
}

print "incr machine\n"
run-utm "qf" "q0" "B" ["1" "1" "1"] ["q0 1 1 right q0" "q0 B 1 stay  qf"]

print "\nbusy beaver\n"
run-utm "halt" "a" "0" [] [
    "a 0 1 right b"
    "a 1 1 left  c"
    "b 0 1 left  a"
    "b 1 1 right b"
    "c 0 1 left  b"
    "c 1 1 stay  halt"
]

print "\nsorting test\n"
run-utm "STOP" "A" "0" ("2 2 2 1 2 2 1 2 1 2 1 2 1 2" | split row " ") [
    "A 1 1 right A"
    "A 2 3 right B"
    "A 0 0 left  E"
    "B 1 1 right B"
    "B 2 2 right B"
    "B 0 0 left  C"
    "C 1 2 left  D"
    "C 2 2 left  C"
    "C 3 2 left  E"
    "D 1 1 left  D"
    "D 2 2 left  D"
    "D 3 1 right A"
    "E 1 1 left  E"
    "E 0 0 right STOP"
]
