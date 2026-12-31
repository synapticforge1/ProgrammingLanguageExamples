# Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu closures cannot change a mutable variable, so the lexer is one loop in main. The line and column of
# every character are worked out first (as main_py counts them), then the tokens are scanned by index.
let all_syms = {
    "*": "Op_multiply", "/": "Op_divide", "%": "Op_mod", "+": "Op_add", "-": "Op_subtract",
    "!": "Op_not", "<": "Op_less", "<=": "Op_lessequal", ">": "Op_greater", ">=": "Op_greaterequal",
    "==": "Op_equal", "!=": "Op_notequal", "=": "Op_assign", "&&": "Op_and", "||": "Op_or",
    "(": "LeftParen", ")": "RightParen", "{": "LeftBrace", "}": "RightBrace", ";": "Semicolon", ",": "Comma"
}
let key_words = {
    "if": "Keyword_if", "else": "Keyword_else", "while": "Keyword_while",
    "print": "Keyword_print", "putc": "Keyword_putc"
}

def fmt [line: int, col: int, name: string, value: string] {
    let l = ($line | into string | fill --alignment right --width 5)
    let c = ($col | into string | fill --alignment right --width 5)
    let n = ($name | fill --alignment left --width 14)
    $"($l)  ($c) ($n)($value)"
}

def main [file?: string] {
    let name = if $file == null { "rsc/input.txt" } else { $file }
    let chars = (open --raw $name | split chars)
    let n = ($chars | length)
    # three empty strings at the end stand for "end of input"
    let cs = ($chars | append ["" "" "" ""])

    # line and column of each character (and of the end of input)
    mut lines = []
    mut cols = []
    mut line = 1
    mut last_nl = -1
    for k in 0..$n {
        $lines = ($lines | append $line)
        $cols = ($cols | append ($k - $last_nl))
        if ($cs | get $k) == "\n" {
            $line += 1
            $last_nl = $k
        }
    }

    mut i = 0
    mut fin = false
    while not $fin {
        while (($cs | get $i) in [" " "\t" "\n" "\r"]) { $i += 1 }
        let c = ($cs | get $i)
        let c1 = ($cs | get ($i + 1))
        let ln = ($lines | get $i)
        let cl = ($cols | get $i)
        if $c == "" {
            print (fmt $ln $cl "End_of_input" "")
            $fin = true
        } else if $c == "/" and $c1 == "*" {
            # comment
            $i += 2
            mut closed = false
            while not $closed {
                if ($cs | get $i) == "" {
                    print $"($ln) ($cl) EOF in comment"
                    exit 1
                } else if ($cs | get $i) == "*" and ($cs | get ($i + 1)) == "/" {
                    $i += 2
                    $closed = true
                } else {
                    $i += 1
                }
            }
        } else if $c == "'" {
            # 'x' - character constants
            if $c1 == "'" {
                print $"($ln) ($cl) empty character constant"
                exit 1
            }
            mut v = 0
            mut width = 3
            if $c1 == "\\" {
                $width = 4
                let c2 = ($cs | get ($i + 2))
                if $c2 == "n" {
                    $v = 10
                } else if $c2 == "\\" {
                    $v = 92
                } else {
                    print $"($ln) ($cl) unknown escape sequence"
                    exit 1
                }
            } else {
                $v = ($c1 | into binary | into int)
            }
            if ($cs | get ($i + $width - 1)) != "'" {
                print $"($ln) ($cl) multi-character constant"
                exit 1
            }
            $i += $width
            print (fmt $ln $cl "Integer" $" ($v)")
        } else if $c in ["<" ">" "=" "!"] {
            # look ahead for '>=', etc.
            if $c1 == "=" {
                print (fmt $ln $cl ($all_syms | get $"($c)=") "")
                $i += 2
            } else {
                print (fmt $ln $cl ($all_syms | get $c) "")
                $i += 1
            }
        } else if $c in ["&" "|"] {
            if $c1 != $c {
                print $"($ln) ($cl) follow: unrecognized character"
                exit 1
            }
            print (fmt $ln $cl ($all_syms | get $"($c)($c)") "")
            $i += 2
        } else if $c == "\"" {
            # "string" (the text keeps its escapes, as the task output shows them)
            mut j = $i + 1
            mut text = ""
            while ($cs | get $j) != "\"" {
                let d = ($cs | get $j)
                if $d == "" {
                    print $"($ln) ($cl) EOF while scanning string literal"
                    exit 1
                }
                if $d == "\n" {
                    print $"($ln) ($cl) EOL while scanning string literal"
                    exit 1
                }
                if $d == "\\" {
                    let e = ($cs | get ($j + 1))
                    if $e != "n" and $e != "\\" {
                        print $"($ln) ($cl) escape sequence unknown"
                        exit 1
                    }
                    $text = $text + $d + $e
                    $j += 2
                } else {
                    $text = $text + $d
                    $j += 1
                }
            }
            print (fmt $ln $cl "String" $" \"($text)\"")
            $i = $j + 1
        } else if $c in ["*" "%" "+" "-" "(" ")" "{" "}" ";" ","] {
            print (fmt $ln $cl ($all_syms | get $c) "")
            $i += 1
        } else if $c == "/" {
            print (fmt $ln $cl "Op_divide" "")
            $i += 1
        } else {
            # identifiers and integers
            mut j = $i
            mut text = ""
            while ($cs | get $j) =~ '^[A-Za-z0-9_]$' {
                $text = $text + ($cs | get $j)
                $j += 1
            }
            if $text == "" {
                print $"($ln) ($cl) ident_or_int: unrecognized character"
                exit 1
            }
            if ($text | str substring 0..0) =~ '^[0-9]$' {
                if $text !~ '^[0-9]+$' {
                    print $"($ln) ($cl) invalid number: ($text)"
                    exit 1
                }
                print (fmt $ln $cl "Integer" $" ($text | into int)")
            } else if $text in ($key_words | columns) {
                print (fmt $ln $cl ($key_words | get $text) "")
            } else {
                print (fmt $ln $cl "Identifier" $" ($text)")
            }
            $i = $j
        }
    }
}
