# Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no built-in eval (source and nu -c need a program text with x spliced in, which this task rules out), so a
# small evaluator parses and evaluates the expression string at run time
# (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
# Each parse function takes the text, the position and the environment and returns {value, pos}.

def skip [s: string, pos: int] {
    mut p = $pos
    while $p < ($s | str length) and ($s | str substring $p..<($p + 1)) == " " { $p += 1 }
    $p
}

def is-digit [c: string] { $c =~ '^[0-9]$' }
def is-alpha [c: string] { $c =~ '^[A-Za-z_]$' }

def parse-atom [s: string, pos: int, bindings: record] {
    let n = ($s | str length)
    mut p = (skip $s $pos)
    let c = if $p < $n { $s | str substring $p..<($p + 1) } else { "" }
    if (is-digit $c) {
        mut v = 0
        while $p < $n and (is-digit ($s | str substring $p..<($p + 1))) {
            $v = $v * 10 + ($s | str substring $p..<($p + 1) | into int)
            $p += 1
        }
        { value: $v, pos: $p }
    } else if (is-alpha $c) {
        let start = $p
        while $p < $n and ((is-alpha ($s | str substring $p..<($p + 1))) or (is-digit ($s | str substring $p..<($p + 1)))) { $p += 1 }
        let name = ($s | str substring $start..<$p)
        if not ($name in ($bindings | columns)) { error make { msg: "unbound name" } }
        { value: ($bindings | get $name), pos: $p }
    } else if $c == "(" {
        let r = (parse-power $s ($p + 1) $bindings)
        let q = (skip $s $r.pos)
        if $q >= $n or ($s | str substring $q..<($q + 1)) != ")" { error make { msg: "expected )" } }
        { value: $r.value, pos: ($q + 1) }
    } else {
        error make { msg: "syntax error" }
    }
}

# power := atom [ "**" power ]   (right associative)
def parse-power [s: string, pos: int, bindings: record] {
    let a = (parse-atom $s $pos $bindings)
    let p = (skip $s $a.pos)
    if ($p + 1) < ($s | str length) and ($s | str substring $p..<($p + 2)) == "**" {
        let e = (parse-power $s ($p + 2) $bindings)
        mut r = 1
        for _ in 0..<$e.value { $r = $r * $a.value }
        { value: $r, pos: $e.pos }
    } else {
        { value: $a.value, pos: $p }
    }
}

def eval-in [code: string, bindings: record] {
    let r = (parse-power $code 0 $bindings)
    if (skip $code $r.pos) != ($code | str length) { error make { msg: "trailing input" } }
    $r.value
}

def eval-with-x [code: string, a: int, b: int] {
    (eval-in $code { x: $b }) - (eval-in $code { x: $a })
}

print (eval-with-x "2 ** x" 3 5)
