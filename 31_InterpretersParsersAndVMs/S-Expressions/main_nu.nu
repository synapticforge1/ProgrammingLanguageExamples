# Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def parse-sexp [sexp: string] {
    let terms = ($sexp | parse --regex '\s*(?:(?<brackl>\()|(?<brackr>\))|(?<num>-?\d+\.\d+|-?\d+)|(?<sq>"[^"]*")|(?<s>[^(^)\s]+))')
    mut stack = []
    mut out = []
    for t in $terms {
        if ($t.brackl | is-not-empty) {
            $stack = ($stack | append [$out])
            $out = []
        } else if ($t.brackr | is-not-empty) {
            if ($stack | is-empty) { error make {msg: "Trouble with nesting of brackets"} }
            let tmpout = $out
            $out = ($stack | last)
            $stack = ($stack | drop 1)
            $out = ($out | append [$tmpout])
        } else if ($t.num | is-not-empty) {
            let v = ($t.num | into float)
            let v = if ($v | math floor) == $v { $v | into int } else { $v }
            $out = ($out | append [$v])
        } else if ($t.sq | is-not-empty) {
            $out = ($out | append [($t.sq | str substring 1..<-1)])
        } else {
            $out = ($out | append [$t.s])
        }
    }
    if not ($stack | is-empty) { error make {msg: "Trouble with nesting of brackets"} }
    $out | first
}

# The parsed list as Python prints it: strings in single quotes, numbers bare.
def repr-sexp [e] {
    let kind = ($e | describe)
    if ($kind | str starts-with "list") {
        "[" + ($e | each {|x| repr-sexp $x } | str join ", ") + "]"
    } else if $kind == "string" {
        "'" + $e + "'"
    } else {
        $e | into string
    }
}

def print-sexp [e] {
    let kind = ($e | describe)
    if ($kind | str starts-with "list") {
        "(" + ($e | each {|x| print-sexp $x } | str join " ") + ")"
    } else if $kind == "string" and ($e =~ '[\s()]') {
        '"' + $e + '"'
    } else {
        $e | into string
    }
}

let sexp = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))"

print $"Input S-expression: '($sexp | str replace --all "\n" '\n')'"
let parsed = (parse-sexp $sexp)
print $"\nParsed to Python: (repr-sexp $parsed)"
print $"\nThen back to: '(print-sexp $parsed)'"
