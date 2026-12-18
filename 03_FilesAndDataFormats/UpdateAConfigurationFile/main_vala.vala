// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_vala/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_vala/ (retries removal: Windows can briefly hold a deleted file).
class Entry {
	public string text; // the line, or the option name
	public string? value;
	public bool is_option;
	public bool disabled;

	public Entry (string text, string? value, bool is_option, bool disabled) {
		this.text = text;
		this.value = value;
		this.is_option = is_option;
		this.disabled = disabled;
	}

	public string render () {
		if (!is_option) {
			return text;
		}
		return (disabled ? "; " : "") + text + (value == null ? "" : " " + value);
	}
}

GenericArray<Entry> contents;
Regex re_option;

Entry? find_option (string name) {
	for (int i = 0; i < contents.length; i++) {
		if (contents[i].is_option && contents[i].text == name) {
			return contents[i];
		}
	}
	return null;
}

void set_option (string name, string? value, bool disabled) {
	string upper = name.up ();
	Entry? opt = find_option (upper);
	if (opt != null) {
		opt.value = value;
		opt.disabled = disabled;
	} else {
		contents.add (new Entry (upper, value, true, disabled));
	}
}

void parse_line (string line) throws RegexError {
	string t = line.strip ();
	var sb = new StringBuilder ();
	// keep printable ASCII (and white space) only, like Python's string.printable
	for (int i = 0; i < t.length; i++) {
		uchar c = (uchar) t[i];
		if ((c >= 32 && c < 127) || (c >= 9 && c <= 13)) {
			sb.append_c ((char) c);
		}
	}
	string s = sb.str;
	MatchInfo mi;
	if (re_option.match (s, 0, out mi)) {
		string name = mi.fetch (2).up ();
		if (find_option (name) == null) {
			string v = mi.fetch (3);
			set_option (name, v == "" ? null : v, mi.fetch (1) != "");
		}
	} else if (!s.has_prefix (";")) {
		contents.add (new Entry (line.chomp (), null, false, false));
	}
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
void remove_work () {
	for (int i = 0; i < 50; i++) {
		FileUtils.remove ("work_vala/config.txt");
		DirUtils.remove ("work_vala");
		if (!FileUtils.test ("work_vala", FileTest.EXISTS)) {
			return;
		}
		Thread.usleep (20000);
	}
	FileUtils.remove ("work_vala/config.txt");
	if (DirUtils.remove ("work_vala") != 0 && FileUtils.test ("work_vala", FileTest.EXISTS)) {
		error ("cannot remove work_vala");
	}
}

int main () {
	try {
		remove_work ();
		DirUtils.create_with_parents ("work_vala", 0755);
		string source;
		FileUtils.get_contents ("rsc/config.txt", out source);
		FileUtils.set_contents ("work_vala/config.txt", source);
		contents = new GenericArray<Entry> ();
		re_option = new Regex ("^\\s*(;*)\\s*(\\w+)(?:\\s+(.+?))?\\s*$");
		string text;
		FileUtils.get_contents ("work_vala/config.txt", out text);
		string[] lines = text.split ("\n");
		int n = lines.length;
		if (n > 0 && lines[n - 1] == "") {
			n--;
		}
		for (int i = 0; i < n; i++) {
			parse_line (lines[i]);
		}
		set_option ("needspeeling", null, true);
		set_option ("seedsremoved", null, false);
		set_option ("numberofbananas", "1024", false);
		set_option ("numberofstrawberries", "62000", false);
		var sb = new StringBuilder ();
		for (int i = 0; i < contents.length; i++) {
			sb.append (contents[i].render ());
			sb.append_c ('\n');
		}
		FileUtils.set_contents ("work_vala/config.txt", sb.str);
		string back;
		FileUtils.get_contents ("work_vala/config.txt", out back);
		print ("%s", back);
		remove_work ();
	} catch (Error e) {
		stderr.printf ("%s\n", e.message);
		return 1;
	}
	return 0;
}
