// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_c3/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_c3/ (retries removal: Windows can briefly hold a deleted file).
// The option regex is matched by hand.
import std::io;
import std::io::file;
import std::io::path;
import std::os;
import std::thread;

struct Entry
{
	String text; // the line, or the option name
	String value;
	bool has_value;
	bool is_option;
	bool disabled;
}

Entry[256] contents;
usz count;
char[16384] pool;
usz pool_len;

fn bool is_space(char c) => c == ' ' || (c >= 9 && c <= 13);

fn bool is_word(char c) => (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || c == '_';

// copy a string into the pool, optionally in capitals
fn String keep(String s, bool upper)
{
	usz start = pool_len;
	foreach (c : s)
	{
		pool[pool_len++] = (upper && c >= 'a' && c <= 'z') ? c - 32 : c;
	}
	return (String)pool[start:s.len];
}

// the Python regex ^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$
fn bool match_option(String s, bool* disabled, String* name, String* value, bool* has_value)
{
	usz n = s.len;
	usz i = 0;
	while (i < n && is_space(s[i])) i++;
	usz j = i;
	while (j < n && s[j] == ';') j++;
	*disabled = j > i;
	i = j;
	while (i < n && is_space(s[i])) i++;
	usz k = i;
	while (k < n && is_word(s[k])) k++;
	if (k == i) return false;
	*name = s[i:k - i];
	*has_value = false;
	if (k == n) return true;
	if (!is_space(s[k])) return false;
	usz m = k;
	while (m < n && is_space(s[m])) m++;
	usz e = n;
	while (e > m && is_space(s[e - 1])) e--;
	if (m == e) return true;
	*value = s[m:e - m];
	*has_value = true;
	return true;
}

fn int find_option(String name)
{
	for (usz i = 0; i < count; i++)
	{
		if (contents[i].is_option && contents[i].text == name) return (int)i;
	}
	return -1;
}

fn void set_option(String name, String value, bool has_value, bool disabled)
{
	String upper = keep(name, true);
	int i = find_option(upper);
	if (i >= 0)
	{
		contents[i].value = value;
		contents[i].has_value = has_value;
		contents[i].disabled = disabled;
	}
	else
	{
		contents[count++] = { upper, value, has_value, true, disabled };
	}
}

fn void parse_line(String line)
{
	usz a = 0;
	usz b = line.len;
	while (a < b && is_space(line[a])) a++;
	while (b > a && is_space(line[b - 1])) b--;
	// keep printable ASCII (and white space) only, like Python's string.printable
	char[512] tmp;
	usz n = 0;
	for (usz i = a; i < b; i++)
	{
		char c = line[i];
		if ((c >= 32 && c < 127) || (c >= 9 && c <= 13)) tmp[n++] = c;
	}
	String s = (String)tmp[:n];
	bool disabled;
	bool has_value;
	String name;
	String value;
	if (match_option(s, &disabled, &name, &value, &has_value))
	{
		String upper = keep(name, true);
		if (find_option(upper) < 0) set_option(upper, keep(value, false), has_value, disabled);
	}
	else if (n == 0 || s[0] != ';')
	{
		usz e = line.len;
		while (e > 0 && is_space(line[e - 1])) e--;
		contents[count++] = { keep(line[:e], false), "", false, false, false };
	}
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete("work_c3/config.txt");
		(void)path::rmdir("work_c3");
		if (!file::is_dir("work_c3")) return;
		thread::sleep_ms(20);
	}
	(void)file::delete("work_c3/config.txt");
	(void)path::rmdir("work_c3");
	if (file::is_dir("work_c3"))
	{
		io::printn("cannot remove work_c3");
		os::exit(1);
	}
}

fn void main()
{
	remove_work();
	(void)path::mkdir("work_c3", true);
	file::save("work_c3/config.txt", file::load_temp("rsc/config.txt")!!)!!;
	char[] data = file::load_temp("work_c3/config.txt")!!;
	usz p = 0;
	while (p < data.len)
	{
		usz q = p;
		while (q < data.len && data[q] != '\n') q++;
		parse_line((String)data[p:q - p]);
		p = q + 1;
	}
	set_option("needspeeling", "", false, true);
	set_option("seedsremoved", "", false, false);
	set_option("numberofbananas", "1024", true, false);
	set_option("numberofstrawberries", "62000", true, false);
	DString out;
	out.tinit();
	for (usz i = 0; i < count; i++)
	{
		Entry e = contents[i];
		if (e.is_option)
		{
			if (e.disabled) out.append("; ");
			out.append(e.text);
			if (e.has_value)
			{
				out.append(" ");
				out.append(e.value);
			}
		}
		else
		{
			out.append(e.text);
		}
		out.append("\n");
	}
	file::save("work_c3/config.txt", out.str_view())!!;
	io::print((String)file::load_temp("work_c3/config.txt")!!);
	remove_work();
}
