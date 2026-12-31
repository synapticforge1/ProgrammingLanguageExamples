# Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
# Transliterated from main_py.py (Rosetta Code has no Nushell solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
# the debug flag and the output-file argument are left out (output goes to stdout).
const MAX_INCLUDE_DEPTH = 5

def fail [message: string] {
    print -e $message
    exit 1
}

def parse-params [params: string]: nothing -> list<string> {
    $params | split row "," | each {|p| $p | str trim }
}

# Replaces each whole word that is a column of table by its value.
def map-words [text: string, table: record]: nothing -> string {
    let keys = ($table | columns)
    mut rest = $text
    mut res = ""
    loop {
        let m = ($rest | parse --regex '^(?s)([^A-Za-z0-9_]*)([A-Za-z0-9_]+)(.*)$')
        if ($m | is-empty) { break }
        let r = ($m | first)
        let w = $r.capture1
        let rep = if ($w in $keys) { $table | get $w } else { $w }
        $res = $res + $r.capture0 + $rep
        $rest = $r.capture2
    }
    $res + $rest
}

def expand-call [st: record, name: string, ptext: string, original: string]: nothing -> string {
    let args = (parse-params $ptext)
    if not ($name in ($st.macros | columns)) { return $original }
    let m = ($st.macros | get $name)
    if ($m.params | length) != ($args | length) { return $original }
    mut table = {}
    for i in 0..<($args | length) {
        let p = ($m.params | get $i)
        if ($p | is-not-empty) { $table = ($table | upsert $p ($args | get $i)) }
    }
    let body = (map-words $m.expr $table)
    map-words $body $st.consts
}

def expand-literal [st: record, text: string]: nothing -> string {
    mut rest = $text
    mut res = ""
    loop {
        let m = ($rest | parse --regex '^(?s)(.*?)#([_a-zA-Z][_a-zA-Z0-9]*)\(([_a-zA-Z0-9., \t]*)\)#(.*)$')
        if ($m | is-empty) { break }
        let r = ($m | first)
        let original = "#" + $r.capture1 + "(" + $r.capture2 + ")#"
        $res = $res + $r.capture0 + (expand-call $st $r.capture1 $r.capture2 $original)
        $rest = $r.capture3
    }
    $res + $rest
}

def preprocess [source: string, depth: int, state: record]: nothing -> record {
    mut st = $state
    let all = ($source | lines)
    let count = ($all | length)
    let ends_with_newline = ($source | str ends-with "\n")
    mut n = 0
    for line in $all {
        let inc = ($line | parse --regex '^#include[ \t]+"([_a-zA-Z][_a-zA-Z0-9./]*)"[ \t]*$')
        let def = ($line | parse --regex '^#define[ \t]+([_a-zA-Z][_a-zA-Z0-9]*)(\(([_a-zA-Z0-9., \t]*)\))? +(.*)$')
        if ($inc | is-not-empty) {
            if $depth + 1 > $MAX_INCLUDE_DEPTH { fail "maximum include depth reached" }
            $st = (preprocess (open --raw ($inc | first).capture0) ($depth + 1) $st)
        } else if ($def | is-not-empty) {
            let d = ($def | first)
            let name = $d.capture0
            if ($d.capture1 | is-empty) {
                if ($name in ($st.consts | columns)) { fail $"illegal constant redefinition '($name)'" }
                $st = ($st | upsert consts ($st.consts | upsert $name $d.capture3))
            } else {
                if ($name in ($st.macros | columns)) { fail $"illegal macro redefinition '($name)'" }
                $st = ($st | upsert macros ($st.macros | upsert $name { params: (parse-params $d.capture2), expr: $d.capture3 }))
            }
        } else {
            let tail = if ($n < $count - 1) or $ends_with_newline { "\n" } else { "" }
            $st = ($st | upsert out ($st.out + (expand-literal $st $line) + $tail))
        }
        $n += 1
    }
    $st
}

def main [infile = "rsc/input.txt"] {
    let st = (preprocess (open --raw $infile) 0 { consts: {}, macros: {}, out: "" })
    print -n $st.out
}
