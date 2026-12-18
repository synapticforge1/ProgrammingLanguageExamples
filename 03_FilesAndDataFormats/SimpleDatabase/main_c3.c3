// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_c3/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
module simdb;

import std::io, std::os, std::io::file, std::io::path, std::thread, std::collections::list, std::time;

const String WORK = "work_c3";
const String DB = "work_c3/simdb.csv";

alias Row = List{String};
alias Rows = List{Row};

struct Args
{
	String command;
	String desc;
	String tag;
	String date;
	List{String} field_keys;
	List{String} field_vals;
	bool interactive;
}

// ---- CSV (quotes, doubled quotes, commas) ----
fn Rows parse_csv(String s)
{
	Rows rows;
	rows.tinit();
	Row row;
	row.tinit();
	DString f = dstring::temp();
	bool inq = false;
	bool has_data = false;
	usz i = 0;
	while (i < s.len)
	{
		char c = s[i];
		if (inq)
		{
			if (c == '"')
			{
				if (i + 1 < s.len && s[i + 1] == '"')
				{
					f.append_char('"');
					i++;
				}
				else
				{
					inq = false;
				}
			}
			else
			{
				f.append_char(c);
			}
		}
		else if (c == '"')
		{
			inq = true;
			has_data = true;
		}
		else if (c == ',')
		{
			row.push(f.str_view().tcopy());
			f.clear();
			has_data = true;
		}
		else if (c == '\n' || c == '\r')
		{
			if (c == '\r' && i + 1 < s.len && s[i + 1] == '\n') i++;
			if (has_data || f.len() > 0)
			{
				row.push(f.str_view().tcopy());
				rows.push(row);
			}
			row = {};
			row.tinit();
			f.clear();
			has_data = false;
		}
		else
		{
			f.append_char(c);
			has_data = true;
		}
		i++;
	}
	if (has_data || f.len() > 0)
	{
		row.push(f.str_view().tcopy());
		rows.push(row);
	}
	return rows;
}

fn bool needs_quote(String f)
{
	foreach (c : f) if (c == ',' || c == '"' || c == '\r' || c == '\n') return true;
	return false;
}

fn void csv_line(DString* out, Row* row)
{
	foreach (i, f : *row)
	{
		if (i > 0) out.append_char(',');
		if (needs_quote(f))
		{
			out.append_char('"');
			foreach (c : f)
			{
				if (c == '"') out.append_char('"');
				out.append_char(c);
			}
			out.append_char('"');
		}
		else
		{
			out.append(f);
		}
	}
	out.append_char('\n');
}

fn String read_text()
{
	char[]? data = file::load_temp(DB);
	if (catch data) return "";
	return (String)data;
}

fn void write_text(String path, String text)
{
	(void)file::save(path, (char[])text);
}

fn bool db_exists() => file::exists(DB);

fn String fld(Row* r, sz i) => i < r.len() ? (*r)[i] : "";

fn void print_record(Row* r)
{
	io::printf("\nDate: %s\nTag: %s\nDesc: %s\nFields: %s\n", fld(r, 3), fld(r, 1), fld(r, 0), fld(r, 2));
}

// ---- commands ----
fn void do_add(Args* a)
{
	// a Python dict: a repeated key keeps its first place and takes the last value
	List{String} keys;
	keys.tinit();
	List{String} vals;
	vals.tinit();
	foreach (i, k : a.field_keys)
	{
		bool found = false;
		foreach (j, k2 : keys)
		{
			if (k2 == k)
			{
				vals[j] = a.field_vals[i];
				found = true;
			}
		}
		if (!found)
		{
			keys.push(k);
			vals.push(a.field_vals[i]);
		}
	}
	DString fields = dstring::temp();
	fields.append_char('{');
	foreach (j, k : keys)
	{
		if (j > 0) fields.append(", ");
		fields.appendf("'%s': '%s'", k, vals[j]);
	}
	fields.append_char('}');
	DString text = dstring::temp();
	text.append(read_text());
	Row rec;
	rec.tinit();
	rec.push(a.desc);
	rec.push(a.tag);
	rec.push(fields.str_view());
	rec.push(a.date);
	csv_line(&text, &rec);
	write_text(DB, text.str_view());
	io::printn("Added record to simdb.csv");
}

fn void do_remove(Args* a)
{
	if (a.desc.len == 0)
	{
		io::printn("Error: -d (description) is required to identify the record to remove.");
		return;
	}
	if (!db_exists())
	{
		io::printn("Database not found.");
		return;
	}
	Rows rows = parse_csv(read_text());
	DString text = dstring::temp();
	foreach (&r : rows)
	{
		if ((*r)[0] != a.desc) csv_line(&text, r);
	}
	write_text(DB, text.str_view());
	io::printfn("Removed records matching \"%s\"", a.desc);
}

fn void do_pl()
{
	if (!db_exists())
	{
		io::printn("Database empty or not found.");
		return;
	}
	Rows rows = parse_csv(read_text());
	if (rows.len() > 0)
	{
		print_record(&rows[rows.len() - 1]);
	}
	else
	{
		io::printn("No records found.");
	}
}

fn void do_pt(Args* a)
{
	if (a.tag.len == 0)
	{
		io::printn("Error: -t (tag) is required for this command.");
		return;
	}
	if (!db_exists())
	{
		io::printn("Database not found.");
		return;
	}
	Rows rows = parse_csv(read_text());
	foreach (&r : rows)
	{
		if (r.len() > 1 && (*r)[1] == a.tag) print_record(r);
	}
}

fn void do_pa()
{
	if (!db_exists())
	{
		io::printn("Database not found.");
		return;
	}
	Rows all = parse_csv(read_text());
	Rows recs;
	recs.tinit();
	foreach (r : all)
	{
		if (r.len() >= 4) recs.push(r);
	}
	if (recs.len() == 0)
	{
		io::printn("No records to display.");
		return;
	}
	// insertion sort: stable
	for (sz i = 1; i < recs.len(); i++)
	{
		Row key = recs[i];
		sz j = i - 1;
		while (j >= 0 && recs[j][3].compare_to(key[3]) > 0)
		{
			recs[j + 1] = recs[j];
			j--;
		}
		recs[j + 1] = key;
	}
	foreach (&r : recs) print_record(r);
}

// returns false when the session should end
fn bool run_logic(Args* a)
{
	switch (a.command)
	{
		case "exit":
			io::printn("Exiting...");
			return false;
		case "add":
			if (a.date.len == 0)
			{
				DateTime dt = datetime::now();
				a.date = string::tformat("%04d-%02d-%02dT%02d:%02d:%02d.000000+00:00", dt.year, (int)dt.month + 1, dt.day, dt.hour, dt.min, dt.sec);
			}
			do_add(a);
		case "remove": do_remove(a);
		case "pl": do_pl();
		case "pt": do_pt(a);
		case "pa": do_pa();
		default:
	}
	return true;
}

fn bool is_command(String s)
{
	return s == "add" || s == "remove" || s == "pl" || s == "pt" || s == "pa" || s == "exit";
}

fn bool parse_args(String[] t, Args* a)
{
	*a = {};
	a.command = "pa";
	a.desc = "";
	a.tag = "";
	a.date = "";
	a.field_keys.tinit();
	a.field_vals.tinit();
	bool have = false;
	usz n = t.len;
	for (usz i = 0; i < n; i++)
	{
		String s = t[i];
		if (s == "-d" || s == "--description")
		{
			if (i + 1 >= n) return false;
			a.desc = t[++i];
		}
		else if (s == "-t" || s == "--tag")
		{
			if (i + 1 >= n) return false;
			a.tag = t[++i];
		}
		else if (s == "-D" || s == "--date")
		{
			if (i + 1 >= n) return false;
			a.date = t[++i];
		}
		else if (s == "-f" || s == "--field")
		{
			if (i + 2 >= n) return false;
			a.field_keys.push(t[i + 1]);
			a.field_vals.push(t[i + 2]);
			i += 2;
		}
		else if (s == "-i" || s == "--interactive")
		{
			a.interactive = true;
		}
		else if (is_command(s))
		{
			if (have) return false;
			a.command = s;
			have = true;
		}
		else
		{
			return false;
		}
	}
	return true;
}

// shlex.split: whitespace, 'single' and "double" quotes
fn List{String} shlex(String s)
{
	List{String} res;
	res.tinit();
	DString cur = dstring::temp();
	bool in_tok = false;
	char q = 0;
	foreach (c : s)
	{
		if (q != 0)
		{
			if (c == q)
			{
				q = 0;
			}
			else
			{
				cur.append_char(c);
			}
		}
		else if (c == '\'' || c == '"')
		{
			q = c;
			in_tok = true;
		}
		else if (c == ' ' || c == '\t')
		{
			if (in_tok)
			{
				res.push(cur.str_view().tcopy());
				cur.clear();
				in_tok = false;
			}
		}
		else
		{
			cur.append_char(c);
			in_tok = true;
		}
	}
	if (in_tok) res.push(cur.str_view().tcopy());
	return res;
}

fn void start_interactive()
{
	io::printn("--- SimDB Interactive Mode (Type 'exit' to quit) ---");
	while (true)
	{
		io::print("\nsimdb> ");
		io::stdout().flush()!!;
		String? l = io::treadline();
		if (catch l) break;
		String line = l.trim();
		if (line.len == 0) continue;
		List{String} toks = shlex(line);
		Args a;
		if (!parse_args(toks.array_view(), &a))
		{
			io::eprintn("simdb: invalid arguments");
			continue;
		}
		if (!run_logic(&a)) break;
	}
}

// Windows can briefly hold a deleted file, so removal retries.
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete(DB);
		(void)path::rmdir(WORK);
		if (!file::is_dir(WORK)) return;
		thread::sleep_ms(20);
	}
	(void)file::delete(DB);
	if (catch path::rmdir(WORK))
	{
		io::eprintn("cannot remove work_c3");
		os::exit(1);
	}
}

fn int main(String[] argv)
{
	remove_work();
	(void)path::mkdir(WORK, true);
	char[] data = file::load_temp("rsc/simdb.csv")!!;
	file::save(DB, data)!!;
	Args a;
	if (parse_args(argv[1..], &a))
	{
		if (a.interactive)
		{
			start_interactive();
		}
		else
		{
			run_logic(&a);
		}
	}
	remove_work();
	return 0;
}
