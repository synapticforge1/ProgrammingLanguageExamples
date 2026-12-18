// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code's Kotlin solution uses a different command set and record format, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_kt/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
import java.io.File
import java.io.FileDescriptor
import java.io.FileOutputStream
import java.io.PrintStream
import java.time.ZoneOffset
import java.time.ZonedDateTime
import java.time.format.DateTimeFormatter

val out = PrintStream(FileOutputStream(FileDescriptor.out), false, "UTF-8")
val work = File("work_kt")
val db = File("work_kt/simdb.csv")

class Args {
    var command = "pa"
    var desc = ""
    var tag = ""
    var date = ""
    val fields = mutableListOf<Pair<String, String>>()
    var interactive = false
}

// ---- CSV (quotes, doubled quotes, commas) ----
fun parseCsv(s: String): List<List<String>> {
    val rows = mutableListOf<List<String>>()
    var row = mutableListOf<String>()
    val f = StringBuilder()
    var inq = false
    var any = false
    var i = 0
    while (i < s.length) {
        val c = s[i]
        if (inq) {
            if (c == '"') {
                if (i + 1 < s.length && s[i + 1] == '"') { f.append('"'); i++ } else inq = false
            } else f.append(c)
        } else if (c == '"') { inq = true; any = true }
        else if (c == ',') { row.add(f.toString()); f.setLength(0); any = true }
        else if (c == '\n' || c == '\r') {
            if (c == '\r' && i + 1 < s.length && s[i + 1] == '\n') i++
            if (any || f.isNotEmpty()) { row.add(f.toString()); rows.add(row) }
            row = mutableListOf(); f.setLength(0); any = false
        } else { f.append(c); any = true }
        i++
    }
    if (any || f.isNotEmpty()) { row.add(f.toString()); rows.add(row) }
    return rows
}

fun csvLine(row: List<String>): String =
    row.joinToString(",") { f ->
        if (f.any { it == ',' || it == '"' || it == '\r' || it == '\n' }) "\"" + f.replace("\"", "\"\"") + "\"" else f
    } + "\n"

fun readRows() = parseCsv(db.readText(Charsets.UTF_8))
fun fld(r: List<String>, i: Int) = if (i < r.size) r[i] else ""

fun printRecord(r: List<String>) {
    out.print("\nDate: ${fld(r, 3)}\nTag: ${fld(r, 1)}\nDesc: ${fld(r, 0)}\nFields: ${fld(r, 2)}\n")
}

// ---- commands ----
fun doAdd(a: Args) {
    // a Python dict: a repeated key keeps its first place and takes the last value
    val d = LinkedHashMap<String, String>()
    for ((k, v) in a.fields) d[k] = v
    val fields = d.entries.joinToString(", ", "{", "}") { "'${it.key}': '${it.value}'" }
    db.appendText(csvLine(listOf(a.desc, a.tag, fields, a.date)), Charsets.UTF_8)
    out.print("Added record to simdb.csv\n")
}

fun doRemove(a: Args) {
    if (a.desc.isEmpty()) { out.print("Error: -d (description) is required to identify the record to remove.\n"); return }
    if (!db.exists()) { out.print("Database not found.\n"); return }
    db.writeText(readRows().filter { it[0] != a.desc }.joinToString("") { csvLine(it) }, Charsets.UTF_8)
    out.print("Removed records matching \"${a.desc}\"\n")
}

fun doPl() {
    if (!db.exists()) { out.print("Database empty or not found.\n"); return }
    val rows = readRows()
    if (rows.isNotEmpty()) printRecord(rows.last()) else out.print("No records found.\n")
}

fun doPt(a: Args) {
    if (a.tag.isEmpty()) { out.print("Error: -t (tag) is required for this command.\n"); return }
    if (!db.exists()) { out.print("Database not found.\n"); return }
    for (r in readRows()) if (r.size > 1 && r[1] == a.tag) printRecord(r)
}

fun doPa() {
    if (!db.exists()) { out.print("Database not found.\n"); return }
    val recs = readRows().filter { it.size >= 4 }
    if (recs.isEmpty()) { out.print("No records to display.\n"); return }
    for (r in recs.sortedBy { it[3] }) printRecord(r) // sortedBy is stable
}

// returns false when the session should end
fun runLogic(a: Args): Boolean {
    when (a.command) {
        "exit" -> { out.print("Exiting...\n"); return false }
        "add" -> {
            if (a.date.isEmpty())
                a.date = ZonedDateTime.now(ZoneOffset.UTC).format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss.SSSSSS")) + "+00:00"
            doAdd(a)
        }
        "remove" -> doRemove(a)
        "pl" -> doPl()
        "pt" -> doPt(a)
        "pa" -> doPa()
    }
    return true
}

fun parseArgs(t: List<String>): Args? {
    val a = Args()
    var have = false
    var i = 0
    while (i < t.size) {
        when (val s = t[i]) {
            "-d", "--description" -> { if (i + 1 >= t.size) return null; a.desc = t[++i] }
            "-t", "--tag" -> { if (i + 1 >= t.size) return null; a.tag = t[++i] }
            "-D", "--date" -> { if (i + 1 >= t.size) return null; a.date = t[++i] }
            "-f", "--field" -> {
                if (i + 2 >= t.size) return null
                a.fields.add(Pair(t[i + 1], t[i + 2]))
                i += 2
            }
            "-i", "--interactive" -> a.interactive = true
            "add", "remove", "pl", "pt", "pa", "exit" -> { if (have) return null; a.command = s; have = true }
            else -> return null
        }
        i++
    }
    return a
}

// shlex.split: whitespace, 'single' and "double" quotes
fun shlex(s: String): List<String> {
    val res = mutableListOf<String>()
    val cur = StringBuilder()
    var inTok = false
    var q = '\u0000'
    for (c in s) {
        if (q != '\u0000') { if (c == q) q = '\u0000' else cur.append(c) }
        else if (c == '\'' || c == '"') { q = c; inTok = true }
        else if (c == ' ' || c == '\t') { if (inTok) { res.add(cur.toString()); cur.setLength(0); inTok = false } }
        else { cur.append(c); inTok = true }
    }
    if (inTok) res.add(cur.toString())
    return res
}

fun startInteractive() {
    out.print("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n")
    while (true) {
        out.print("\nsimdb> ")
        out.flush()
        val line = (readLine() ?: break).trim()
        if (line.isEmpty()) continue
        val a = parseArgs(shlex(line))
        if (a == null) { System.err.println("simdb: invalid arguments"); continue }
        if (!runLogic(a)) break
    }
}

fun removeWork() {
    for (i in 0 until 50) {
        try { work.deleteRecursively() } catch (e: Exception) { }
        val there = try { work.exists() } catch (e: Exception) { true }
        if (!there) return
        Thread.sleep(20)
    }
    if (!work.deleteRecursively()) throw RuntimeException("cannot remove work_kt")
}

fun main(args: Array<String>) {
    removeWork()
    work.mkdirs()
    File("rsc/simdb.csv").copyTo(db, overwrite = true)
    val a = parseArgs(args.toList())
    if (a != null) {
        if (a.interactive) startInteractive() else runLogic(a)
    }
    removeWork()
    out.flush()
}
