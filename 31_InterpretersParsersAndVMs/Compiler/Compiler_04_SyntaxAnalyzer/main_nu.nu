# Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
const TOKEN_NAMES = ["End_of_input" "Op_multiply" "Op_divide" "Op_mod" "Op_add" "Op_subtract" "Op_negate" "Op_not"
    "Op_less" "Op_lessequal" "Op_greater" "Op_greaterequal" "Op_equal" "Op_notequal" "Op_assign" "Op_and" "Op_or"
    "Keyword_if" "Keyword_else" "Keyword_while" "Keyword_print" "Keyword_putc" "LeftParen" "RightParen" "LeftBrace"
    "RightBrace" "Semicolon" "Comma" "Identifier" "Integer" "String"]

const NODE_NAMES = ["Identifier" "String" "Integer" "Sequence" "If" "Prtc" "Prts" "Prti" "While" "Assign" "Negate"
    "Not" "Multiply" "Divide" "Mod" "Add" "Subtract" "Less" "LessEqual" "Greater" "GreaterEqual" "Equal" "NotEqual"
    "And" "Or"]

# precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
const PRECEDENCE = [-1 13 13 13 12 12 14 14 10 10 10 10 9 9 -1 5 4 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1]
# node type made for each binary operator token
const BINARY_NODE = [-1 12 13 14 15 16 -1 -1 17 18 19 20 21 22 -1 23 24]

# token numbers: Sub 5, Add 4, Negate 6, Not 7, Assign 14, If 17, Else 18, While 19, Print 20, Putc 21,
# Lparen 22, Rparen 23, Lbrace 24, Rbrace 25, Semi 26, Comma 27, Ident 28, Integer 29, String 30
# node numbers: Ident 0, String 1, Integer 2, Sequence 3, If 4, Prtc 5, Prts 6, Prti 7, While 8, Assign 9,
# Negate 10, Not 11

# The parser state st is {toks, pos, cur}; each parse function returns {st, node}.
def get-tok [st: record] {
    let p = $st.pos
    let t = if $p < ($st.toks | length) { $st.toks | get $p } else { {tok: 0 ln: 0 col: 0 text: ""} }
    $st | merge {pos: ($p + 1) cur: $t}
}

def make-node [typ: int, left, right] {
    {t: $typ l: $left r: $right v: ""}
}

def make-leaf [typ: int, value: string] {
    {t: $typ l: null r: null v: $value}
}

def report-error [ln: int, col: int, msg: string] {
    error make {msg: $"\(($ln), ($col)\) error : ($msg)"}
}

def expect [st: record, msg: string, s: int] {
    if $st.cur.tok == $s {
        get-tok $st
    } else {
        report-error $st.cur.ln $st.cur.col $"($msg): Expecting '($TOKEN_NAMES | get $s)', found '($TOKEN_NAMES | get $st.cur.tok)'"
    }
}

def expr [st0: record, p: int] {
    mut st = $st0
    mut x: any = null
    let tk = $st.cur.tok
    if $tk == 22 {
        let r = (paren-expr $st)
        $st = $r.st
        $x = $r.node
    } else if $tk == 5 or $tk == 4 {
        $st = (get-tok $st)
        let r = (expr $st ($PRECEDENCE | get 6))
        $st = $r.st
        $x = if $tk == 5 { make-node 10 $r.node null } else { $r.node }
    } else if $tk == 7 {
        $st = (get-tok $st)
        let r = (expr $st ($PRECEDENCE | get 7))
        $st = $r.st
        $x = (make-node 11 $r.node null)
    } else if $tk == 28 {
        $x = (make-leaf 0 $st.cur.text)
        $st = (get-tok $st)
    } else if $tk == 29 {
        $x = (make-leaf 2 $st.cur.text)
        $st = (get-tok $st)
    } else {
        report-error $st.cur.ln $st.cur.col $"Expecting a primary, found: ($TOKEN_NAMES | get $tk)"
    }
    loop {
        let c = $st.cur.tok
        let pr = ($PRECEDENCE | get $c)
        if not ($pr >= 4 and $pr <= 13 and $pr >= $p) { break }
        $st = (get-tok $st)
        let r = (expr $st ($pr + 1))
        $st = $r.st
        $x = (make-node ($BINARY_NODE | get $c) $x $r.node)
    }
    {st: $st node: $x}
}

def paren-expr [st0: record] {
    mut st = (expect $st0 "parenExpr" 22)
    let r = (expr $st 0)
    $st = (expect $r.st "parenExpr" 23)
    {st: $st node: $r.node}
}

def stmt [st0: record] {
    mut st = $st0
    mut t: any = null
    let tk = $st.cur.tok
    if $tk == 17 {
        $st = (get-tok $st)
        let e = (paren-expr $st)
        let s = (stmt $e.st)
        $st = $s.st
        mut s2: any = null
        if $st.cur.tok == 18 {
            $st = (get-tok $st)
            let r = (stmt $st)
            $st = $r.st
            $s2 = $r.node
        }
        $t = (make-node 4 $e.node (make-node 4 $s.node $s2))
    } else if $tk == 21 {
        $st = (get-tok $st)
        let e = (paren-expr $st)
        $t = (make-node 5 $e.node null)
        $st = (expect $e.st "Putc" 26)
    } else if $tk == 20 {
        $st = (get-tok $st)
        $st = (expect $st "Print" 22)
        loop {
            mut e: any = null
            if $st.cur.tok == 30 {
                $e = (make-node 6 (make-leaf 1 $st.cur.text) null)
                $st = (get-tok $st)
            } else {
                let r = (expr $st 0)
                $st = $r.st
                $e = (make-node 7 $r.node null)
            }
            $t = (make-node 3 $t $e)
            if $st.cur.tok != 27 { break }
            $st = (get-tok $st)
        }
        $st = (expect $st "Print" 23)
        $st = (expect $st "Print" 26)
    } else if $tk == 26 {
        $st = (get-tok $st)
    } else if $tk == 28 {
        let v = (make-leaf 0 $st.cur.text)
        $st = (get-tok $st)
        $st = (expect $st "assign" 14)
        let r = (expr $st 0)
        $t = (make-node 9 $v $r.node)
        $st = (expect $r.st "assign" 26)
    } else if $tk == 19 {
        $st = (get-tok $st)
        let e = (paren-expr $st)
        let s = (stmt $e.st)
        $st = $s.st
        $t = (make-node 8 $e.node $s.node)
    } else if $tk == 24 {
        $st = (get-tok $st)
        while $st.cur.tok != 25 and $st.cur.tok != 0 {
            let r = (stmt $st)
            $st = $r.st
            $t = (make-node 3 $t $r.node)
        }
        $st = (expect $st "Lbrace" 25)
    } else if $tk == 0 {
    } else {
        report-error $st.cur.ln $st.cur.col $"expecting start of statement, found '($TOKEN_NAMES | get $tk)'"
    }
    {st: $st node: $t}
}

def parse-program [toks: list] {
    mut st = (get-tok {toks: $toks pos: 0 cur: {tok: 0 ln: 0 col: 0 text: ""}})
    mut t: any = null
    loop {
        let r = (stmt $st)
        $st = $r.st
        $t = (make-node 3 $t $r.node)
        if $st.cur.tok == 0 { break }
    }
    $t
}

def prt-ast [t] {
    if $t == null {
        [";"]
    } else if $t.t in [0 1 2] {
        [$"($NODE_NAMES | get $t.t | fill --width 14)($t.v)"]
    } else {
        [($NODE_NAMES | get $t.t)] ++ (prt-ast $t.l) ++ (prt-ast $t.r)
    }
}

def main [file?: string] {
    let in_name = if $file == null { "rsc/input.txt" } else { $file }
    let toks = (open --raw $in_name
        | lines
        | where {|l| ($l | str trim) != "" }
        | each {|l|
            let m = ($l | parse --regex '^\s*(?<ln>\d+)\s+(?<col>\d+)\s+(?<name>\S+)\s*(?<text>.*?)\s*$' | first)
            let tok = ($TOKEN_NAMES | enumerate | where item == $m.name | get index.0)
            {tok: $tok ln: ($m.ln | into int) col: ($m.col | into int) text: $m.text}
        })
    prt-ast (parse-program $toks) | str join "\n" | print
}
