// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
const int MAX_INCLUDE_DEPTH = 5;

class Macro {
	public string[] params;
	public string expr;
	public Macro (string[] params, string expr) {
		this.params = params;
		this.expr = expr;
	}
}

HashTable<string, string> constants;
HashTable<string, Macro> macros;
StringBuilder output;

bool is_word (char c) {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
}

bool is_ident_start (char c) {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
}

bool is_param_char (char c) {
	return is_word (c) || c == '.' || c == ',' || c == ' ' || c == '\t';
}

void fail (string message) {
	stderr.printf ("%s\n", message);
	Process.exit (1);
}

// #include "file" -> file name, or null
string? match_include (string line) {
	if (!line.has_prefix ("#include")) return null;
	int i = 8, n = line.length;
	if (i >= n || (line[i] != ' ' && line[i] != '\t')) return null;
	while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i >= n || line[i] != '"') return null;
	i++;
	int b = i;
	if (i >= n || !is_ident_start (line[i])) return null;
	while (i < n && (is_word (line[i]) || line[i] == '.' || line[i] == '/')) i++;
	if (i >= n || line[i] != '"') return null;
	string name = line.substring (b, i - b);
	i++;
	while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
	return i == n ? name : null;
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR; params is null for a constant
bool match_define (string line, out string name, out string? params, out string expr) {
	name = "";
	params = null;
	expr = "";
	if (!line.has_prefix ("#define")) return false;
	int i = 7, n = line.length;
	if (i >= n || (line[i] != ' ' && line[i] != '\t')) return false;
	while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i >= n || !is_ident_start (line[i])) return false;
	int b = i;
	while (i < n && is_word (line[i])) i++;
	string nm = line.substring (b, i - b);
	string? ps = null;
	if (i < n && line[i] == '(') {
		i++;
		int pb = i;
		while (i < n && is_param_char (line[i])) i++;
		if (i >= n || line[i] != ')') return false;
		ps = line.substring (pb, i - pb);
		i++;
	}
	if (i >= n || line[i] != ' ') return false;
	while (i < n && line[i] == ' ') i++;
	name = nm;
	params = ps;
	expr = line.substring (i);
	return true;
}

string[] parse_parameters (string params) {
	string[] parts = params.split (",");
	for (int i = 0; i < parts.length; i++) parts[i] = parts[i].strip ();
	return parts;
}

// Appends text with each whole word replaced by the macro's argument (use_params) or the constant of that name.
string map_words (string text, string[] params, string[] args, bool use_params) {
	var res = new StringBuilder ();
	int i = 0, n = text.length;
	while (i < n) {
		if (is_word (text[i])) {
			int j = i;
			while (j < n && is_word (text[j])) j++;
			string w = text.substring (i, j - i);
			string rep = w;
			if (use_params) {
				for (int k = params.length - 1; k >= 0; k--) {
					if (params[k] == w) {
						rep = args[k];
						break;
					}
				}
			} else if (constants.contains (w)) {
				rep = constants[w];
			}
			res.append (rep);
			i = j;
		} else {
			res.append_c (text[i]);
			i++;
		}
	}
	return res.str;
}

string expand_call (string name, string param_text, string original) {
	string[] args = parse_parameters (param_text);
	if (!macros.contains (name)) return original;
	Macro m = macros[name];
	if (args.length != m.params.length) return original;
	string body = map_words (m.expr, m.params, args, true);
	return map_words (body, new string[0], new string[0], false);
}

string expand_literal (string text) {
	var res = new StringBuilder ();
	int n = text.length, i = 0;
	while (i < n) {
		if (text[i] == '#') {
			int j = i + 1;
			if (j < n && is_ident_start (text[j])) {
				while (j < n && is_word (text[j])) j++;
				string name = text.substring (i + 1, j - i - 1);
				if (j < n && text[j] == '(') {
					j++;
					int b = j;
					while (j < n && is_param_char (text[j])) j++;
					if (j + 1 < n && text[j] == ')' && text[j + 1] == '#') {
						res.append (expand_call (name, text.substring (b, j - b), text.substring (i, j + 2 - i)));
						i = j + 2;
						continue;
					}
				}
			}
			res.append_c ('#');
			i++;
		} else {
			res.append_c (text[i]);
			i++;
		}
	}
	return res.str;
}

string read_text (string name) {
	string contents;
	try {
		FileUtils.get_contents (name, out contents);
	} catch (FileError e) {
		fail (e.message);
		contents = "";
	}
	return contents;
}

void preprocess (string source, int depth) {
	string[] lines = source.split ("\n");
	bool ends_with_newline = source.has_suffix ("\n");
	int count = lines.length;
	if (lines[count - 1] == "") count--;
	for (int n = 0; n < count; n++) {
		string line = lines[n];
		string? inc = match_include (line);
		if (inc != null) {
			if (depth + 1 > MAX_INCLUDE_DEPTH) fail ("maximum include depth reached");
			preprocess (read_text (inc), depth + 1);
			continue;
		}
		string name, expr;
		string? ps;
		if (match_define (line, out name, out ps, out expr)) {
			if (ps == null) {
				if (constants.contains (name)) fail ("illegal constant redefinition '%s'".printf (name));
				constants[name] = expr;
			} else {
				if (macros.contains (name)) fail ("illegal macro redefinition '%s'".printf (name));
				macros[name] = new Macro (parse_parameters (ps), expr);
			}
			continue;
		}
		output.append (expand_literal (line));
		if (n < count - 1 || ends_with_newline) output.append_c ('\n');
	}
}

void main (string[] args) {
	constants = new HashTable<string, string> (str_hash, str_equal);
	macros = new HashTable<string, Macro> (str_hash, str_equal);
	output = new StringBuilder ();
	string infile = args.length > 1 ? args[1] : "rsc/input.txt";
	preprocess (read_text (infile), 0);
	print ("%s", output.str);
}
