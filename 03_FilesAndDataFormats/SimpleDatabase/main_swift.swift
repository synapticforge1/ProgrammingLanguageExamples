// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_swift/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
import Foundation

let work = "work_swift"
let db = "work_swift/simdb.csv"
let fm = FileManager.default

struct Args {
    var command = "pa"
    var desc = ""
    var tag = ""
    var date = ""
    var fields: [(String, String)] = []
    var interactive = false
}

typealias Row = [String]

// ---- CSV (quotes, doubled quotes, commas) ----
func parseCsv(_ text: String) -> [Row] {
    var rows: [Row] = []
    var row: Row = []
    var f = ""
    var inq = false
    var any = false
    let cs = Array(text.unicodeScalars)
    var i = 0
    while i < cs.count {
        let c = cs[i]
        if inq {
            if c == "\"" {
                if i + 1 < cs.count && cs[i + 1] == "\"" { f.unicodeScalars.append(c); i += 1 } else { inq = false }
            } else { f.unicodeScalars.append(c) }
        } else if c == "\"" {
            inq = true; any = true
        } else if c == "," {
            row.append(f); f = ""; any = true
        } else if c == "\n" || c == "\r" {
            if c == "\r" && i + 1 < cs.count && cs[i + 1] == "\n" { i += 1 }
            if any || !f.isEmpty { row.append(f); rows.append(row) }
            row = []; f = ""; any = false
        } else {
            f.unicodeScalars.append(c); any = true
        }
        i += 1
    }
    if any || !f.isEmpty { row.append(f); rows.append(row) }
    return rows
}

func csvLine(_ row: Row) -> String {
    let parts = row.map { (f: String) -> String in
        if f.contains(",") || f.contains("\"") || f.contains("\r") || f.contains("\n") {
            return "\"" + f.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return f
    }
    return parts.joined(separator: ",") + "\n"
}

func readText() -> String { (try? String(contentsOfFile: db, encoding: .utf8)) ?? "" }
func writeText(_ t: String) { try? t.write(toFile: db, atomically: false, encoding: .utf8) }
func dbExists() -> Bool { fm.fileExists(atPath: db) }
func fld(_ r: Row, _ i: Int) -> String { i < r.count ? r[i] : "" }

func printRecord(_ r: Row) {
    print("\nDate: \(fld(r, 3))\nTag: \(fld(r, 1))\nDesc: \(fld(r, 0))\nFields: \(fld(r, 2))")
}

// ---- commands ----
func doAdd(_ a: Args) {
    // a Python dict: a repeated key keeps its first place and takes the last value
    var keys: [String] = []
    var vals: [String] = []
    for (k, v) in a.fields {
        if let j = keys.firstIndex(of: k) { vals[j] = v } else { keys.append(k); vals.append(v) }
    }
    let fields = "{" + keys.indices.map { "'\(keys[$0])': '\(vals[$0])'" }.joined(separator: ", ") + "}"
    writeText(readText() + csvLine([a.desc, a.tag, fields, a.date]))
    print("Added record to simdb.csv")
}

func doRemove(_ a: Args) {
    if a.desc.isEmpty { print("Error: -d (description) is required to identify the record to remove."); return }
    if !dbExists() { print("Database not found."); return }
    writeText(parseCsv(readText()).filter { $0[0] != a.desc }.map(csvLine).joined())
    print("Removed records matching \"\(a.desc)\"")
}

func doPl() {
    if !dbExists() { print("Database empty or not found."); return }
    let rows = parseCsv(readText())
    if let last = rows.last { printRecord(last) } else { print("No records found.") }
}

func doPt(_ a: Args) {
    if a.tag.isEmpty { print("Error: -t (tag) is required for this command."); return }
    if !dbExists() { print("Database not found."); return }
    for r in parseCsv(readText()) where r.count > 1 && r[1] == a.tag { printRecord(r) }
}

func doPa() {
    if !dbExists() { print("Database not found."); return }
    var recs = parseCsv(readText()).filter { $0.count >= 4 }
    if recs.isEmpty { print("No records to display."); return }
    // insertion sort by the UTF-8 bytes of the date: stable
    for i in 1..<max(recs.count, 1) {
        let key = recs[i]
        var j = i - 1
        while j >= 0 && key[3].utf8.lexicographicallyPrecedes(recs[j][3].utf8) {
            recs[j + 1] = recs[j]
            j -= 1
        }
        recs[j + 1] = key
    }
    for r in recs { printRecord(r) }
}

func two(_ n: Int) -> String { n < 10 ? "0\(n)" : "\(n)" }

// returns false when the session should end
func runLogic(_ a: inout Args) -> Bool {
    switch a.command {
    case "exit":
        print("Exiting...")
        return false
    case "add":
        if a.date.isEmpty {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = TimeZone(identifier: "UTC")!
            let c = cal.dateComponents([.year, .month, .day, .hour, .minute, .second], from: Date())
            a.date = "\(c.year!)-\(two(c.month!))-\(two(c.day!))T\(two(c.hour!)):\(two(c.minute!)):\(two(c.second!)).000000+00:00"
        }
        doAdd(a)
    case "remove": doRemove(a)
    case "pl": doPl()
    case "pt": doPt(a)
    case "pa": doPa()
    default: break
    }
    return true
}

func parseArgs(_ t: [String]) -> Args? {
    var a = Args()
    var have = false
    var i = 0
    while i < t.count {
        let s = t[i]
        switch s {
        case "-d", "--description":
            if i + 1 >= t.count { return nil }
            i += 1; a.desc = t[i]
        case "-t", "--tag":
            if i + 1 >= t.count { return nil }
            i += 1; a.tag = t[i]
        case "-D", "--date":
            if i + 1 >= t.count { return nil }
            i += 1; a.date = t[i]
        case "-f", "--field":
            if i + 2 >= t.count { return nil }
            a.fields.append((t[i + 1], t[i + 2]))
            i += 2
        case "-i", "--interactive":
            a.interactive = true
        case "add", "remove", "pl", "pt", "pa", "exit":
            if have { return nil }
            a.command = s; have = true
        default:
            return nil
        }
        i += 1
    }
    return a
}

// shlex.split: whitespace, 'single' and "double" quotes
func shlex(_ s: String) -> [String] {
    var res: [String] = []
    var cur = ""
    var inTok = false
    var q: Character? = nil
    for c in s {
        if let qq = q {
            if c == qq { q = nil } else { cur.append(c) }
        } else if c == "'" || c == "\"" {
            q = c; inTok = true
        } else if c == " " || c == "\t" {
            if inTok { res.append(cur); cur = ""; inTok = false }
        } else {
            cur.append(c); inTok = true
        }
    }
    if inTok { res.append(cur) }
    return res
}

func startInteractive() {
    print("--- SimDB Interactive Mode (Type 'exit' to quit) ---")
    while true {
        print("\nsimdb> ", terminator: "")
        fflush(stdout)
        guard let l = readLine() else { break }
        let line = l.trimmingCharacters(in: .whitespacesAndNewlines)
        if line.isEmpty { continue }
        guard var a = parseArgs(shlex(line)) else {
            FileHandle.standardError.write("simdb: invalid arguments\n".data(using: .utf8)!)
            continue
        }
        if !runLogic(&a) { break }
    }
}

// Windows can briefly hold a deleted file, so removal retries.
func removeWork() {
    for _ in 0..<50 {
        try? fm.removeItem(atPath: work)
        if !fm.fileExists(atPath: work) { return }
        Thread.sleep(forTimeInterval: 0.02)
    }
    try! fm.removeItem(atPath: work)
}

removeWork()
try fm.createDirectory(atPath: work, withIntermediateDirectories: true)
try fm.copyItem(atPath: "rsc/simdb.csv", toPath: db)
if var a = parseArgs(Array(CommandLine.arguments.dropFirst())) {
    if a.interactive { startInteractive() } else { _ = runLogic(&a) }
}
removeWork()
