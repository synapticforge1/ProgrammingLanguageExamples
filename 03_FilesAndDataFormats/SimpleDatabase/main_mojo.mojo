# Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# Mojo's std has no CSV reader or writer and no date formatting, so (D79) Python's csv, io and datetime modules are called through interop; everything else is Mojo.
# Works on a copy of rsc/simdb.csv in work_mojo/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.python import Python, PythonObject
from std.sys import argv, stdin
from std.time import sleep

comptime work = "work_mojo"
comptime db = "work_mojo/simdb.csv"


struct Args(Copyable, Movable):
    var command: String
    var desc: String
    var tag: String
    var date: String
    var fkeys: List[String]
    var fvals: List[String]
    var interactive: Bool

    def __init__(out self):
        self.command = "pa"
        self.desc = ""
        self.tag = ""
        self.date = ""
        self.fkeys = []
        self.fvals = []
        self.interactive = False


# ---- files and CSV (Python's csv module) ----
def read_text() raises -> String:
    with open(db, "r") as f:
        return f.read()


def write_text(text: String) raises:
    with open(db, "w") as f:
        f.write(text)


def read_rows() raises -> List[List[String]]:
    var csv = Python.import_module("csv")
    var io = Python.import_module("io")
    var rows: List[List[String]] = []
    for row in csv.reader(io.StringIO(read_text())):
        var n = len(row)
        if n == 0:
            continue
        var r: List[String] = []
        for i in range(n):
            r.append(String(row[i]))
        rows.append(r^)
    return rows^


def csv_text(rows: List[List[String]]) raises -> String:
    var csv = Python.import_module("csv")
    var io = Python.import_module("io")
    var sio = io.StringIO()
    var wr = csv.writer(sio, lineterminator="\n")
    for r in rows:
        var pl = Python.list()
        for f in r:
            pl.append(PythonObject(f))
        wr.writerow(pl)
    return String(sio.getvalue())


def fld(r: List[String], i: Int) -> String:
    if i < len(r):
        return r[i]
    return ""


def print_record(r: List[String]):
    print("\nDate: " + fld(r, 3) + "\nTag: " + fld(r, 1) + "\nDesc: " + fld(r, 0) + "\nFields: " + fld(r, 2))


# ---- commands ----
def do_add(a: Args) raises:
    # a Python dict: a repeated key keeps its first place and takes the last value
    var keys: List[String] = []
    var vals: List[String] = []
    for i in range(len(a.fkeys)):
        var found = -1
        for j in range(len(keys)):
            if keys[j] == a.fkeys[i]:
                found = j
        if found >= 0:
            vals[found] = a.fvals[i]
        else:
            keys.append(a.fkeys[i])
            vals.append(a.fvals[i])
    var fields = String("{")
    for j in range(len(keys)):
        if j > 0:
            fields += ", "
        fields += "'" + keys[j] + "': '" + vals[j] + "'"
    fields += "}"
    var rec: List[String] = [a.desc, a.tag, fields, a.date]
    var one: List[List[String]] = [rec^]
    write_text(read_text() + csv_text(one))
    print("Added record to simdb.csv")


def do_remove(a: Args) raises:
    if a.desc == "":
        print("Error: -d (description) is required to identify the record to remove.")
        return
    if not exists(db):
        print("Database not found.")
        return
    var kept: List[List[String]] = []
    for r in read_rows():
        if r[0] != a.desc:
            kept.append(r.copy())
    write_text(csv_text(kept))
    print('Removed records matching "' + a.desc + '"')


def do_pl() raises:
    if not exists(db):
        print("Database empty or not found.")
        return
    var rows = read_rows()
    if len(rows) > 0:
        print_record(rows[len(rows) - 1])
    else:
        print("No records found.")


def do_pt(a: Args) raises:
    if a.tag == "":
        print("Error: -t (tag) is required for this command.")
        return
    if not exists(db):
        print("Database not found.")
        return
    for r in read_rows():
        if len(r) > 1 and r[1] == a.tag:
            print_record(r)


def do_pa() raises:
    if not exists(db):
        print("Database not found.")
        return
    var recs: List[List[String]] = []
    for r in read_rows():
        if len(r) >= 4:
            recs.append(r.copy())
    if len(recs) == 0:
        print("No records to display.")
        return
    # insertion sort of the indices by date: stable
    var order: List[Int] = []
    for i in range(len(recs)):
        var j = len(order)
        while j > 0 and recs[order[j - 1]][3] > recs[i][3]:
            j -= 1
        order.insert(j, i)
    for k in range(len(order)):
        print_record(recs[order[k]])


# returns False when the session should end
def run_logic(mut a: Args) raises -> Bool:
    if a.command == "exit":
        print("Exiting...")
        return False
    elif a.command == "add":
        if a.date == "":
            var dt = Python.import_module("datetime")
            a.date = String(dt.datetime.now(dt.timezone.utc).isoformat())
        do_add(a)
    elif a.command == "remove":
        do_remove(a)
    elif a.command == "pl":
        do_pl()
    elif a.command == "pt":
        do_pt(a)
    elif a.command == "pa":
        do_pa()
    return True


def is_command(s: String) -> Bool:
    return s == "add" or s == "remove" or s == "pl" or s == "pt" or s == "pa" or s == "exit"


# returns False for anything argparse would reject
def parse_args(t: List[String], mut a: Args) -> Bool:
    var have = False
    var n = len(t)
    var i = 0
    while i < n:
        var s = t[i]
        if s == "-d" or s == "--description":
            if i + 1 >= n:
                return False
            i += 1
            a.desc = t[i]
        elif s == "-t" or s == "--tag":
            if i + 1 >= n:
                return False
            i += 1
            a.tag = t[i]
        elif s == "-D" or s == "--date":
            if i + 1 >= n:
                return False
            i += 1
            a.date = t[i]
        elif s == "-f" or s == "--field":
            if i + 2 >= n:
                return False
            a.fkeys.append(t[i + 1])
            a.fvals.append(t[i + 2])
            i += 2
        elif s == "-i" or s == "--interactive":
            a.interactive = True
        elif is_command(s):
            if have:
                return False
            a.command = s
            have = True
        else:
            return False
        i += 1
    return True


# shlex.split: whitespace, 'single' and "double" quotes
def shlex(s: String) -> List[String]:
    var res: List[String] = []
    var cur: List[UInt8] = []
    var in_tok = False
    var q = UInt8(0)
    var sq = UInt8(ord("'"))
    var dq = UInt8(ord('"'))
    var sp = UInt8(ord(" "))
    var tab = UInt8(ord("\t"))
    for c in s.as_bytes():
        if q != 0:
            if c == q:
                q = 0
            else:
                cur.append(c)
        elif c == sq or c == dq:
            q = c
            in_tok = True
        elif c == sp or c == tab:
            if in_tok:
                res.append(String(unsafe_from_utf8=cur))
                cur = []
                in_tok = False
        else:
            cur.append(c)
            in_tok = True
    if in_tok:
        res.append(String(unsafe_from_utf8=cur))
    return res^


def read_all_stdin() raises -> String:
    var data: List[UInt8] = []
    var buf = List[UInt8](length=4096, fill=0)
    var fd = stdin
    while True:
        var n = fd.read_bytes(Span(buf))
        if n <= 0:
            break
        for i in range(n):
            data.append(buf[i])
    return String(unsafe_from_utf8=data)


def start_interactive() raises:
    print("--- SimDB Interactive Mode (Type 'exit' to quit) ---")
    # input() drops the rest of a redirected stdin after one line, so all of stdin is read first
    var lines = read_all_stdin().split("\n")
    var count = len(lines)
    if count > 0 and lines[count - 1].byte_length() == 0:
        count -= 1
    var next_line = 0
    while True:
        print("\nsimdb> ", end="")
        if next_line >= count:
            break
        var raw = String(lines[next_line])
        next_line += 1
        var line = String(raw.strip())
        if line.byte_length() == 0:
            continue
        var a = Args()
        if not parse_args(shlex(line), a):
            print("simdb: invalid arguments")
            continue
        if not run_logic(a):
            break


# Windows can briefly hold a deleted file, so removal retries.
def remove_work() raises:
    for _ in range(50):
        try:
            if exists(db):
                remove(db)
            if exists(work):
                rmdir(work)
        except:
            pass
        if not exists(work):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def main() raises:
    remove_work()
    if not exists(work):
        mkdir(work)
    var data: String
    with open("rsc/simdb.csv", "r") as f:
        data = f.read()
    write_text(data)
    var t: List[String] = []
    var av = argv()
    for i in range(1, len(av)):
        t.append(String(av[i]))
    var a = Args()
    if parse_args(t, a):
        if a.interactive:
            start_interactive()
        else:
            _ = run_logic(a)
    remove_work()
