// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code's D solution uses fixed book records and other commands, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_d/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
import std.algorithm;
import std.array;
import std.datetime;
import std.file;
import std.format;
import std.stdio;
import std.string;
import core.thread;

enum work = "work_d";
enum db = "work_d/simdb.csv";

struct Args {
    string command = "pa", desc, tag, date;
    string[][] fields;
    bool interactive;
}

// ---- CSV (quotes, doubled quotes, commas) ----
string[][] parseCsv(string s) {
    string[][] rows;
    string[] row;
    Appender!string f;
    bool inq = false, any = false;
    for (size_t i = 0; i < s.length; i++) {
        char c = s[i];
        if (inq) {
            if (c == '"') {
                if (i + 1 < s.length && s[i + 1] == '"') { f.put('"'); i++; } else inq = false;
            } else f.put(c);
        } else if (c == '"') { inq = true; any = true; }
        else if (c == ',') { row ~= f.data; f = appender!string(); any = true; }
        else if (c == '\n' || c == '\r') {
            if (c == '\r' && i + 1 < s.length && s[i + 1] == '\n') i++;
            if (any || f.data.length > 0) { row ~= f.data; rows ~= row; }
            row = null; f = appender!string(); any = false;
        } else { f.put(c); any = true; }
    }
    if (any || f.data.length > 0) { row ~= f.data; rows ~= row; }
    return rows;
}

string csvLine(const string[] row) {
    string[] parts;
    foreach (f; row) {
        if (f.canFind(',') || f.canFind('"') || f.canFind('\r') || f.canFind('\n'))
            parts ~= "\"" ~ f.replace("\"", "\"\"") ~ "\"";
        else
            parts ~= f;
    }
    return parts.join(",") ~ "\n";
}

string[][] readRows() { return parseCsv(readText(db)); }
string fld(const string[] r, size_t i) { return i < r.length ? r[i] : ""; }

void printRecord(const string[] r) {
    write("\nDate: ", fld(r, 3), "\nTag: ", fld(r, 1), "\nDesc: ", fld(r, 0), "\nFields: ", fld(r, 2), "\n");
}

// ---- commands ----
void doAdd(Args a) {
    // a Python dict: a repeated key keeps its first place and takes the last value
    string[] keys, vals;
    foreach (kv; a.fields) {
        auto j = keys.countUntil(kv[0]);
        if (j < 0) { keys ~= kv[0]; vals ~= kv[1]; } else vals[j] = kv[1];
    }
    string[] parts;
    foreach (i, k; keys) parts ~= "'" ~ k ~ "': '" ~ vals[i] ~ "'";
    string fields = "{" ~ parts.join(", ") ~ "}";
    append(db, csvLine([a.desc, a.tag, fields, a.date]));
    write("Added record to simdb.csv\n");
}

void doRemove(Args a) {
    if (a.desc.length == 0) { write("Error: -d (description) is required to identify the record to remove.\n"); return; }
    if (!exists(db)) { write("Database not found.\n"); return; }
    string o;
    foreach (r; readRows()) if (r[0] != a.desc) o ~= csvLine(r);
    std.file.write(db, o);
    write("Removed records matching \"", a.desc, "\"\n");
}

void doPl() {
    if (!exists(db)) { write("Database empty or not found.\n"); return; }
    auto rows = readRows();
    if (rows.length > 0) printRecord(rows[$ - 1]); else write("No records found.\n");
}

void doPt(Args a) {
    if (a.tag.length == 0) { write("Error: -t (tag) is required for this command.\n"); return; }
    if (!exists(db)) { write("Database not found.\n"); return; }
    foreach (r; readRows()) if (r.length > 1 && r[1] == a.tag) printRecord(r);
}

void doPa() {
    if (!exists(db)) { write("Database not found.\n"); return; }
    string[][] recs;
    foreach (r; readRows()) if (r.length >= 4) recs ~= r;
    if (recs.length == 0) { write("No records to display.\n"); return; }
    recs.sort!((x, y) => x[3] < y[3], SwapStrategy.stable);
    foreach (r; recs) printRecord(r);
}

// returns false when the session should end
bool runLogic(ref Args a) {
    switch (a.command) {
        case "exit": write("Exiting...\n"); return false;
        case "add":
            if (a.date.length == 0) {
                auto n = Clock.currTime(UTC());
                a.date = format("%04d-%02d-%02dT%02d:%02d:%02d.%06d+00:00", n.year, cast(int) n.month, n.day,
                        n.hour, n.minute, n.second, n.fracSecs.total!"usecs");
            }
            doAdd(a);
            break;
        case "remove": doRemove(a); break;
        case "pl": doPl(); break;
        case "pt": doPt(a); break;
        case "pa": doPa(); break;
        default: break;
    }
    return true;
}

bool parseArgs(const string[] t, out Args a) {
    bool have = false;
    for (size_t i = 0; i < t.length; i++) {
        string s = t[i];
        switch (s) {
            case "-d": case "--description": if (i + 1 >= t.length) return false; a.desc = t[++i]; break;
            case "-t": case "--tag": if (i + 1 >= t.length) return false; a.tag = t[++i]; break;
            case "-D": case "--date": if (i + 1 >= t.length) return false; a.date = t[++i]; break;
            case "-f": case "--field":
                if (i + 2 >= t.length) return false;
                a.fields ~= [t[i + 1], t[i + 2]];
                i += 2;
                break;
            case "-i": case "--interactive": a.interactive = true; break;
            case "add": case "remove": case "pl": case "pt": case "pa": case "exit":
                if (have) return false;
                a.command = s; have = true;
                break;
            default: return false;
        }
    }
    return true;
}

// shlex.split: whitespace, 'single' and "double" quotes
string[] shlex(string s) {
    string[] res;
    string cur;
    bool inTok = false;
    char q = 0;
    foreach (char c; s) {
        if (q != 0) { if (c == q) q = 0; else cur ~= c; }
        else if (c == '\'' || c == '"') { q = c; inTok = true; }
        else if (c == ' ' || c == '\t') { if (inTok) { res ~= cur; cur = ""; inTok = false; } }
        else { cur ~= c; inTok = true; }
    }
    if (inTok) res ~= cur;
    return res;
}

void startInteractive() {
    write("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n");
    for (;;) {
        write("\nsimdb> ");
        stdout.flush();
        string l = readln();
        if (l is null) break;
        string line = l.strip();
        if (line.length == 0) continue;
        Args a;
        if (!parseArgs(shlex(line), a)) { stderr.writeln("simdb: invalid arguments"); continue; }
        if (!runLogic(a)) break;
    }
}

void removeWork() {
    foreach (i; 0 .. 50) {
        try { if (exists(work)) rmdirRecurse(work); } catch (Exception e) { }
        bool there;
        try { there = exists(work); } catch (Exception e) { there = true; }
        if (!there) return;
        Thread.sleep(dur!"msecs"(20));
    }
    if (exists(work)) rmdirRecurse(work);
}

void main(string[] argv) {
    removeWork();
    mkdirRecurse(work);
    copy("rsc/simdb.csv", db);
    Args a;
    if (parseArgs(argv[1 .. $], a)) {
        if (a.interactive) startInteractive(); else runLogic(a);
    }
    removeWork();
}
