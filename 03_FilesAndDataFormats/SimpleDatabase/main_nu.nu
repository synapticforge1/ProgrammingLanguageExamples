# Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works on a copy of rsc/simdb.csv in work_nu/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). Uses Nu's own `from csv` / `to csv`. Stdin is read whole through findstr, as in TruthTable. -h help text and Python's repr quoting rules are not reproduced.

const WORK = "work_nu"
const DB = "work_nu/simdb.csv"

def read-rows [] {
    open --raw $DB | from csv --noheaders --no-infer --flexible
}

def fld [r: record, i: int] {
    $r | get -o $"column($i)" | default ""
}

def print-record [r: record] {
    print $"\nDate: (fld $r 3)\nTag: (fld $r 1)\nDesc: (fld $r 0)\nFields: (fld $r 2)"
}

def write-rows [rows: list] {
    if ($rows | is-empty) { "" | save --force --raw $DB } else { $rows | to csv --noheaders | save --force --raw $DB }
}

# ---- commands ----
def do-add [a: record] {
    # a Python dict: a repeated key keeps its first place and takes the last value (a record does the same)
    mut d = {}
    for kv in $a.fields {
        $d = ($d | upsert ($kv | get 0) ($kv | get 1))
    }
    let fields = "{" + ($d | items {|k, v| $"'($k)': '($v)'" } | str join ", ") + "}"
    [{column0: $a.desc, column1: $a.tag, column2: $fields, column3: $a.date}] | to csv --noheaders | save --append --raw $DB
    print "Added record to simdb.csv"
}

def do-remove [a: record] {
    if $a.desc == "" {
        print "Error: -d (description) is required to identify the record to remove."
    } else if not ($DB | path exists) {
        print "Database not found."
    } else {
        write-rows (read-rows | where {|r| (fld $r 0) != $a.desc })
        print $"Removed records matching \"($a.desc)\""
    }
}

def do-pl [] {
    if not ($DB | path exists) {
        print "Database empty or not found."
    } else {
        let rows = (read-rows)
        if ($rows | is-empty) { print "No records found." } else { print-record ($rows | last) }
    }
}

def do-pt [a: record] {
    if $a.tag == "" {
        print "Error: -t (tag) is required for this command."
    } else if not ($DB | path exists) {
        print "Database not found."
    } else {
        for r in (read-rows | where {|r| ($r | columns | length) > 1 and (fld $r 1) == $a.tag }) { print-record $r }
    }
}

def do-pa [] {
    if not ($DB | path exists) {
        print "Database not found."
    } else {
        let recs = (read-rows | where {|r| ($r | columns | length) >= 4 })
        if ($recs | is-empty) {
            print "No records to display."
        } else {
            # sort-by is stable
            for r in ($recs | sort-by column3) { print-record $r }
        }
    }
}

# returns false when the session should end
def run-logic [a: record] {
    match $a.command {
        "exit" => { print "Exiting..."; false }
        "add" => {
            let date = if $a.date == "" { date now | date to-timezone UTC | format date "%Y-%m-%dT%H:%M:%S%.6f+00:00" } else { $a.date }
            do-add ($a | upsert date $date)
            true
        }
        "remove" => { do-remove $a; true }
        "pl" => { do-pl; true }
        "pt" => { do-pt $a; true }
        "pa" => { do-pa; true }
        _ => { true }
    }
}

# the parsed arguments as a record; ok is false for anything argparse would reject
def parse-args [t: list<string>] {
    mut a = {command: "pa", desc: "", tag: "", date: "", fields: [], interactive: false, ok: true}
    mut have = false
    mut i = 0
    let n = ($t | length)
    while $i < $n and $a.ok {
        let s = ($t | get $i)
        if $s in ["-d" "--description"] {
            if $i + 1 >= $n { $a.ok = false } else { $i += 1; $a.desc = ($t | get $i) }
        } else if $s in ["-t" "--tag"] {
            if $i + 1 >= $n { $a.ok = false } else { $i += 1; $a.tag = ($t | get $i) }
        } else if $s in ["-D" "--date"] {
            if $i + 1 >= $n { $a.ok = false } else { $i += 1; $a.date = ($t | get $i) }
        } else if $s in ["-f" "--field"] {
            if $i + 2 >= $n { $a.ok = false } else {
                $a.fields = ($a.fields | append [[($t | get ($i + 1)) ($t | get ($i + 2))]])
                $i += 2
            }
        } else if $s in ["-i" "--interactive"] {
            $a.interactive = true
        } else if $s in ["add" "remove" "pl" "pt" "pa" "exit"] and (not $have) {
            $a.command = $s
            $have = true
        } else {
            $a.ok = false
        }
        $i += 1
    }
    $a
}

# shlex.split: whitespace, 'single' and "double" quotes
def shlex [s: string] {
    mut res = []
    mut cur = ""
    mut in_tok = false
    mut q = ""
    for c in ($s | split chars) {
        if $q != "" {
            if $c == $q { $q = "" } else { $cur = $cur + $c }
        } else if $c == "'" or $c == '"' {
            $q = $c
            $in_tok = true
        } else if $c == " " or $c == "\t" {
            if $in_tok { $res = ($res | append $cur); $cur = ""; $in_tok = false }
        } else {
            $cur = $cur + $c
            $in_tok = true
        }
    }
    if $in_tok { $res = ($res | append $cur) }
    $res
}

def start-interactive [] {
    print "--- SimDB Interactive Mode (Type 'exit' to quit) ---"
    # Note (Nu): its own `input` waits for a console when stdin is a pipe, so findstr (Windows) or cat reads all of stdin first;
    # the lines are then taken one per prompt.
    let input_lines = ((if $nu.os-info.name == "windows" { ^findstr "^" } else { ^cat }) | lines)
    mut next = 0
    loop {
        print -n "\nsimdb> "
        if $next >= ($input_lines | length) { break }
        let line = ($input_lines | get $next | str trim)
        $next += 1
        if $line == "" { continue }
        let a = (parse-args (shlex $line))
        if not $a.ok {
            print -e "simdb: invalid arguments"
            continue
        }
        if not (run-logic $a) { break }
    }
}

# Windows can briefly hold a deleted file, so removal retries.
def remove-work [] {
    for _ in 1..50 {
        try { rm -r -f $WORK }
        if not ($WORK | path exists) { return }
        sleep 20ms
    }
    rm -r -f $WORK
}

def main [...args: string] {
    remove-work
    mkdir $WORK
    cp rsc/simdb.csv $DB
    let a = (parse-args $args)
    if $a.ok {
        if $a.interactive { start-interactive } else { run-logic $a | ignore }
    }
    remove-work
}
