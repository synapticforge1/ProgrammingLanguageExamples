// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code's Java solution uses other commands and a different record format, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_java/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;

public class Main {
    static final Path WORK = Paths.get("work_java"), DB = Paths.get("work_java/simdb.csv");
    static PrintStream out = new PrintStream(new FileOutputStream(FileDescriptor.out), false, StandardCharsets.UTF_8);

    static class Args {
        String command = "pa", desc = "", tag = "", date = "";
        List<String[]> fields = new ArrayList<>();
        boolean interactive;
    }

    // ---- CSV (quotes, doubled quotes, commas) ----
    static List<List<String>> parseCsv(String s) {
        List<List<String>> rows = new ArrayList<>();
        List<String> row = new ArrayList<>();
        StringBuilder f = new StringBuilder();
        boolean inq = false, any = false;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (inq) {
                if (c == '"') {
                    if (i + 1 < s.length() && s.charAt(i + 1) == '"') { f.append('"'); i++; } else inq = false;
                } else f.append(c);
            } else if (c == '"') { inq = true; any = true; }
            else if (c == ',') { row.add(f.toString()); f.setLength(0); any = true; }
            else if (c == '\n' || c == '\r') {
                if (c == '\r' && i + 1 < s.length() && s.charAt(i + 1) == '\n') i++;
                if (any || f.length() > 0) { row.add(f.toString()); rows.add(row); }
                row = new ArrayList<>(); f.setLength(0); any = false;
            } else { f.append(c); any = true; }
        }
        if (any || f.length() > 0) { row.add(f.toString()); rows.add(row); }
        return rows;
    }

    static String csvLine(List<String> row) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < row.size(); i++) {
            if (i > 0) sb.append(',');
            String f = row.get(i);
            if (f.matches("(?s).*[,\"\r\n].*")) sb.append('"').append(f.replace("\"", "\"\"")).append('"');
            else sb.append(f);
        }
        return sb.append('\n').toString();
    }

    static boolean exists() { return Files.exists(DB); }
    static List<List<String>> readRows() throws IOException { return parseCsv(Files.readString(DB, StandardCharsets.UTF_8)); }
    static String fld(List<String> r, int i) { return i < r.size() ? r.get(i) : ""; }

    static void printRecord(List<String> r) {
        out.print("\nDate: " + fld(r, 3) + "\nTag: " + fld(r, 1) + "\nDesc: " + fld(r, 0) + "\nFields: " + fld(r, 2) + "\n");
    }

    // ---- commands ----
    static void doAdd(Args a) throws IOException {
        // a Python dict: a repeated key keeps its first place and takes the last value
        LinkedHashMap<String, String> d = new LinkedHashMap<>();
        for (String[] kv : a.fields) d.put(kv[0], kv[1]);
        StringBuilder fields = new StringBuilder("{");
        for (Map.Entry<String, String> e : d.entrySet()) {
            if (fields.length() > 1) fields.append(", ");
            fields.append("'").append(e.getKey()).append("': '").append(e.getValue()).append("'");
        }
        fields.append("}");
        Files.writeString(DB, csvLine(List.of(a.desc, a.tag, fields.toString(), a.date)), StandardCharsets.UTF_8,
                StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        out.print("Added record to simdb.csv\n");
    }

    static void doRemove(Args a) throws IOException {
        if (a.desc.isEmpty()) { out.print("Error: -d (description) is required to identify the record to remove.\n"); return; }
        if (!exists()) { out.print("Database not found.\n"); return; }
        StringBuilder sb = new StringBuilder();
        for (List<String> r : readRows()) if (!r.get(0).equals(a.desc)) sb.append(csvLine(r));
        Files.writeString(DB, sb.toString(), StandardCharsets.UTF_8);
        out.print("Removed records matching \"" + a.desc + "\"\n");
    }

    static void doPl() throws IOException {
        if (!exists()) { out.print("Database empty or not found.\n"); return; }
        List<List<String>> rows = readRows();
        if (!rows.isEmpty()) printRecord(rows.get(rows.size() - 1)); else out.print("No records found.\n");
    }

    static void doPt(Args a) throws IOException {
        if (a.tag.isEmpty()) { out.print("Error: -t (tag) is required for this command.\n"); return; }
        if (!exists()) { out.print("Database not found.\n"); return; }
        for (List<String> r : readRows()) if (r.size() > 1 && r.get(1).equals(a.tag)) printRecord(r);
    }

    static void doPa() throws IOException {
        if (!exists()) { out.print("Database not found.\n"); return; }
        List<List<String>> recs = new ArrayList<>();
        for (List<String> r : readRows()) if (r.size() >= 4) recs.add(r);
        if (recs.isEmpty()) { out.print("No records to display.\n"); return; }
        recs.sort(Comparator.comparing(r -> r.get(3))); // List.sort is stable
        for (List<String> r : recs) printRecord(r);
    }

    // returns false when the session should end
    static boolean runLogic(Args a) throws IOException {
        switch (a.command) {
            case "exit": out.print("Exiting...\n"); return false;
            case "add":
                if (a.date.isEmpty())
                    a.date = ZonedDateTime.now(ZoneOffset.UTC).format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss.SSSSSS")) + "+00:00";
                doAdd(a); break;
            case "remove": doRemove(a); break;
            case "pl": doPl(); break;
            case "pt": doPt(a); break;
            case "pa": doPa(); break;
        }
        return true;
    }

    static Args parseArgs(List<String> t) {
        Args a = new Args();
        boolean have = false;
        for (int i = 0; i < t.size(); i++) {
            String s = t.get(i);
            switch (s) {
                case "-d": case "--description": if (i + 1 >= t.size()) return null; a.desc = t.get(++i); break;
                case "-t": case "--tag": if (i + 1 >= t.size()) return null; a.tag = t.get(++i); break;
                case "-D": case "--date": if (i + 1 >= t.size()) return null; a.date = t.get(++i); break;
                case "-f": case "--field":
                    if (i + 2 >= t.size()) return null;
                    a.fields.add(new String[]{t.get(i + 1), t.get(i + 2)});
                    i += 2; break;
                case "-i": case "--interactive": a.interactive = true; break;
                case "add": case "remove": case "pl": case "pt": case "pa": case "exit":
                    if (have) return null;
                    a.command = s; have = true; break;
                default: return null;
            }
        }
        return a;
    }

    // shlex.split: whitespace, 'single' and "double" quotes
    static List<String> shlex(String s) {
        List<String> res = new ArrayList<>();
        StringBuilder cur = new StringBuilder();
        boolean in = false;
        char q = 0;
        for (char c : s.toCharArray()) {
            if (q != 0) { if (c == q) q = 0; else cur.append(c); }
            else if (c == '\'' || c == '"') { q = c; in = true; }
            else if (c == ' ' || c == '\t') { if (in) { res.add(cur.toString()); cur.setLength(0); in = false; } }
            else { cur.append(c); in = true; }
        }
        if (in) res.add(cur.toString());
        return res;
    }

    static void startInteractive() throws IOException {
        out.print("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n");
        BufferedReader in = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
        for (;;) {
            out.print("\nsimdb> ");
            out.flush();
            String line = in.readLine();
            if (line == null) break;
            line = line.strip();
            if (line.isEmpty()) continue;
            Args a = parseArgs(shlex(line));
            if (a == null) { System.err.println("simdb: invalid arguments"); continue; }
            if (!runLogic(a)) break;
        }
    }

    static void removeWork() throws IOException {
        for (int i = 0; i < 50; i++) {
            try {
                Files.deleteIfExists(DB);
                Files.deleteIfExists(WORK);
            } catch (IOException e) { /* still held: retry */ }
            boolean there;
            try { there = Files.exists(WORK); } catch (RuntimeException e) { there = true; }
            if (!there) return;
            try { Thread.sleep(20); } catch (InterruptedException e) { }
        }
        Files.deleteIfExists(DB);
        Files.deleteIfExists(WORK);
    }

    public static void main(String[] args) throws Exception {
        removeWork();
        Files.createDirectories(WORK);
        Files.copy(Paths.get("rsc/simdb.csv"), DB, StandardCopyOption.REPLACE_EXISTING);
        Args a = parseArgs(Arrays.asList(args));
        if (a != null) {
            if (a.interactive) startInteractive(); else runLogic(a);
        }
        removeWork();
        out.flush();
    }
}
