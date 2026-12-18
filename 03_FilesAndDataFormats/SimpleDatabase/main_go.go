// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code's Go solution uses a JSON file and other commands, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_go/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
package main

import (
	"bufio"
	"fmt"
	"os"
	"sort"
	"strings"
	"time"
)

type Args struct {
	command     string
	desc, tag   string
	date        string
	fields      [][2]string
	interactive bool
}

var dbname = "work_go/simdb.csv"

// ---- CSV (quotes, doubled quotes, commas) ----
func parseCSV(text string) [][]string {
	var rows [][]string
	var row []string
	var f strings.Builder
	inq, any := false, false
	rs := []rune(text)
	for i := 0; i < len(rs); i++ {
		c := rs[i]
		if inq {
			if c == '"' {
				if i+1 < len(rs) && rs[i+1] == '"' {
					f.WriteRune('"')
					i++
				} else {
					inq = false
				}
			} else {
				f.WriteRune(c)
			}
		} else if c == '"' {
			inq, any = true, true
		} else if c == ',' {
			row = append(row, f.String())
			f.Reset()
			any = true
		} else if c == '\n' || c == '\r' {
			if c == '\r' && i+1 < len(rs) && rs[i+1] == '\n' {
				i++
			}
			if any || f.Len() > 0 {
				row = append(row, f.String())
				rows = append(rows, row)
			}
			row, any = nil, false
			f.Reset()
		} else {
			f.WriteRune(c)
			any = true
		}
	}
	if any || f.Len() > 0 {
		row = append(row, f.String())
		rows = append(rows, row)
	}
	return rows
}

func csvLine(row []string) string {
	out := make([]string, len(row))
	for i, f := range row {
		if strings.ContainsAny(f, ",\"\r\n") {
			f = "\"" + strings.ReplaceAll(f, "\"", "\"\"") + "\""
		}
		out[i] = f
	}
	return strings.Join(out, ",") + "\n"
}

func readRows() [][]string {
	b, err := os.ReadFile(dbname)
	if err != nil {
		return nil
	}
	return parseCSV(string(b))
}

func exists() bool { _, err := os.Stat(dbname); return err == nil }

func field(r []string, i int) string {
	if i < len(r) {
		return r[i]
	}
	return ""
}

func printRecord(r []string) {
	fmt.Printf("\nDate: %s\nTag: %s\nDesc: %s\nFields: %s\n", field(r, 3), field(r, 1), field(r, 0), field(r, 2))
}

// ---- commands ----
func doAdd(a *Args) {
	// a Python dict: a repeated key keeps its first place and takes the last value
	var keys, vals []string
	for _, kv := range a.fields {
		found := false
		for i, k := range keys {
			if k == kv[0] {
				vals[i], found = kv[1], true
			}
		}
		if !found {
			keys, vals = append(keys, kv[0]), append(vals, kv[1])
		}
	}
	parts := make([]string, len(keys))
	for i := range keys {
		parts[i] = "'" + keys[i] + "': '" + vals[i] + "'"
	}
	f, err := os.OpenFile(dbname, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0644)
	if err != nil {
		panic(err)
	}
	f.WriteString(csvLine([]string{a.desc, a.tag, "{" + strings.Join(parts, ", ") + "}", a.date}))
	f.Close()
	fmt.Println("Added record to simdb.csv")
}

func doRemove(a *Args) {
	if a.desc == "" {
		fmt.Println("Error: -d (description) is required to identify the record to remove.")
		return
	}
	if !exists() {
		fmt.Println("Database not found.")
		return
	}
	var sb strings.Builder
	for _, r := range readRows() {
		if r[0] != a.desc {
			sb.WriteString(csvLine(r))
		}
	}
	os.WriteFile(dbname, []byte(sb.String()), 0644)
	fmt.Printf("Removed records matching \"%s\"\n", a.desc)
}

func doPl() {
	if !exists() {
		fmt.Println("Database empty or not found.")
		return
	}
	rows := readRows()
	if len(rows) > 0 {
		printRecord(rows[len(rows)-1])
	} else {
		fmt.Println("No records found.")
	}
}

func doPt(a *Args) {
	if a.tag == "" {
		fmt.Println("Error: -t (tag) is required for this command.")
		return
	}
	if !exists() {
		fmt.Println("Database not found.")
		return
	}
	for _, r := range readRows() {
		if len(r) > 1 && r[1] == a.tag {
			printRecord(r)
		}
	}
}

func doPa() {
	if !exists() {
		fmt.Println("Database not found.")
		return
	}
	var recs [][]string
	for _, r := range readRows() {
		if len(r) >= 4 {
			recs = append(recs, r)
		}
	}
	if len(recs) == 0 {
		fmt.Println("No records to display.")
		return
	}
	sort.SliceStable(recs, func(i, j int) bool { return recs[i][3] < recs[j][3] })
	for _, r := range recs {
		printRecord(r)
	}
}

// returns false when the session should end
func runLogic(a *Args) bool {
	switch a.command {
	case "exit":
		fmt.Println("Exiting...")
		return false
	case "add":
		if a.date == "" {
			a.date = time.Now().UTC().Format("2006-01-02T15:04:05.000000") + "+00:00"
		}
		doAdd(a)
	case "remove":
		doRemove(a)
	case "pl":
		doPl()
	case "pt":
		doPt(a)
	case "pa":
		doPa()
	}
	return true
}

func parseArgs(toks []string) (*Args, bool) {
	a := &Args{}
	have := false
	for i := 0; i < len(toks); i++ {
		t := toks[i]
		val := func() string {
			i++
			if i >= len(toks) {
				return "\x00"
			}
			return toks[i]
		}
		switch t {
		case "-d", "--description":
			a.desc = val()
		case "-t", "--tag":
			a.tag = val()
		case "-D", "--date":
			a.date = val()
		case "-f", "--field":
			k, v := val(), val()
			a.fields = append(a.fields, [2]string{k, v})
		case "-i", "--interactive":
			a.interactive = true
		default:
			switch t {
			case "add", "remove", "pl", "pt", "pa", "exit":
				if have {
					return nil, false
				}
				a.command, have = t, true
			default:
				return nil, false
			}
		}
	}
	if !have {
		a.command = "pa"
	}
	if a.desc == "\x00" || a.tag == "\x00" || a.date == "\x00" {
		return nil, false
	}
	for _, kv := range a.fields {
		if kv[0] == "\x00" || kv[1] == "\x00" {
			return nil, false
		}
	}
	return a, true
}

// shlex.split: whitespace, 'single' and "double" quotes
func shlex(s string) []string {
	var out []string
	var cur strings.Builder
	in, q := false, rune(0)
	for _, c := range s {
		switch {
		case q != 0:
			if c == q {
				q = 0
			} else {
				cur.WriteRune(c)
			}
		case c == '\'' || c == '"':
			q, in = c, true
		case c == ' ' || c == '\t':
			if in {
				out = append(out, cur.String())
				cur.Reset()
				in = false
			}
		default:
			cur.WriteRune(c)
			in = true
		}
	}
	if in {
		out = append(out, cur.String())
	}
	return out
}

func startInteractive() {
	fmt.Println("--- SimDB Interactive Mode (Type 'exit' to quit) ---")
	sc := bufio.NewScanner(os.Stdin)
	for {
		fmt.Print("\nsimdb> ")
		if !sc.Scan() {
			break
		}
		line := strings.TrimSpace(sc.Text())
		if line == "" {
			continue
		}
		a, ok := parseArgs(shlex(line))
		if !ok {
			fmt.Fprintln(os.Stderr, "simdb: invalid arguments")
			continue
		}
		if !runLogic(a) {
			break
		}
	}
}

func removeWork(dir string) {
	for i := 0; i < 50; i++ {
		os.RemoveAll(dir)
		if _, err := os.Stat(dir); os.IsNotExist(err) {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
	if err := os.RemoveAll(dir); err != nil {
		panic("cannot remove " + dir)
	}
}

func main() {
	removeWork("work_go")
	os.MkdirAll("work_go", 0755)
	data, err := os.ReadFile("rsc/simdb.csv")
	if err != nil {
		panic(err)
	}
	os.WriteFile(dbname, data, 0644)
	a, ok := parseArgs(os.Args[1:])
	if ok {
		if a.interactive {
			startInteractive()
		} else {
			runLogic(a)
		}
	}
	removeWork("work_go")
}
