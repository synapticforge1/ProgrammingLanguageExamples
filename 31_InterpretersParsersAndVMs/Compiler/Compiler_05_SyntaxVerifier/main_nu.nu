# Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Reads the statements from the first argument when given, otherwise rsc/input.txt; Nu closures cannot change outer variables, so each function returns the new position and a result record.
def ch [chars: list, i: int] {
    $chars | get -o $i | default ""
}

def is-digit [c: string] { $c =~ '^[0-9]$' }
def is-alpha [c: string] { $c =~ '^[a-zA-Z]$' }
def is-alnum [c: string] { $c =~ '^[a-zA-Z0-9]$' }

def skip-ws [chars: list, pos: int] {
    mut p = $pos
    while ((ch $chars $p) =~ '^\s$') { $p += 1 }
    $p
}

# the word s starts at pos and is not followed by a letter, digit or underscore
def test [chars: list, pos: int, s: string] {
    let n = ($s | str length)
    let there = ($chars | skip $pos | first $n | str join "")
    let next = (ch $chars ($pos + $n))
    ($there == $s) and (not (is-alnum $next)) and ($next != "_")
}

def bad [pos: int, msg: string] {
    {ok: false, pos: $pos, msg: $msg}
}

def expr [chars: list, pos0: int, level: int] {
    mut pos = (skip-ws $chars $pos0)
    if (ch $chars $pos) == "(" {
        let r = (expr $chars ($pos + 1) 0)
        if not $r.ok { return $r }
        $pos = $r.pos
        if (ch $chars $pos) != ")" { return (bad $pos "missing close paren") }
        $pos += 1
    } else if $level <= 4 and (test $chars $pos "not") {
        let r = (expr $chars ($pos + 3) 6)
        if not $r.ok { return $r }
        $pos = $r.pos
    } else if (test $chars $pos "or") or (test $chars $pos "and") or (test $chars $pos "not") {
        return (bad $pos "expected a primary, found an operator")
    } else if (is-digit (ch $chars $pos)) {
        while (is-digit (ch $chars $pos)) { $pos += 1 }
    } else if (is-alpha (ch $chars $pos)) {
        while ((is-alnum (ch $chars $pos)) or ((ch $chars $pos) == "_")) { $pos += 1 }
    } else {
        return (bad $pos "expected a primary")
    }

    # then look for zero or more valid following operators
    loop {
        $pos = (skip-ws $chars $pos)
        let c = (ch $chars $pos)
        if $level <= 2 and (test $chars $pos "or") {
            let r = (expr $chars ($pos + 2) 3)
            if not $r.ok { return $r }
            $pos = $r.pos
        } else if $level <= 3 and (test $chars $pos "and") {
            let r = (expr $chars ($pos + 3) 4)
            if not $r.ok { return $r }
            $pos = $r.pos
        } else if $level <= 4 and ($c == "=" or $c == "<") {
            let r = (expr $chars ($pos + 1) 5)
            if not $r.ok { return $r }
            $pos = $r.pos
        } else if $level == 5 and ($c == "=" or $c == "<") {
            return (bad $pos "non-associative")
        } else if $level <= 6 and ($c == "+" or $c == "-") {
            let r = (expr $chars ($pos + 1) 7)
            if not $r.ok { return $r }
            $pos = $r.pos
        } else if $level <= 7 and ($c == "*" or $c == "/") {
            let r = (expr $chars ($pos + 1) 8)
            if not $r.ok { return $r }
            $pos = $r.pos
        } else {
            break
        }
    }
    {ok: true, pos: $pos, msg: ""}
}

def parse [source: string] {
    let chars = ($source | split chars)
    mut r = (expr $chars 0 0)
    if $r.ok and $r.pos < ($chars | length) {
        $r = (bad $r.pos "unexpected character following valid parse")
    }
    if $r.ok {
        print $" true  ($source)"
    } else {
        let pad = (1..($r.pos + 7) | each { " " } | str join "")
        print $"false  ($source)"
        print $"($pad)^ ($r.msg)"
    }
}

def main [file?: string] {
    let path = ($file | default "rsc/input.txt")
    for line in (open --raw $path | lines) {
        if $line != "" { parse $line }
    }
}
