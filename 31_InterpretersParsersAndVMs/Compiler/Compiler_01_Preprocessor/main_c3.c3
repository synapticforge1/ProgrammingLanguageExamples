// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import std::io, std::collections::list, libc;

const int MAX_INCLUDE_DEPTH = 5;

struct Constant
{
	String name;
	String text;
}

struct Macro
{
	String name;
	String[] params;
	String expr;
}

struct Define
{
	bool ok;
	bool has_params;
	String name;
	String params;
	String expr;
}

List{Constant} constants;
List{Macro} macros;
DString output;

fn bool is_word(char c) => (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
fn bool is_ident_start(char c) => (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
fn bool is_param_char(char c) => is_word(c) || c == '.' || c == ',' || c == ' ' || c == '\t';

fn void fail(String message)
{
	io::eprintn(message);
	libc::exit(1);
}

// #include "file" -> file name, or "" when the line is not an include
fn String match_include(String line)
{
	if (!line.starts_with("#include")) return "";
	usz i = 8;
	usz n = line.len;
	if (i >= n || (line[i] != ' ' && line[i] != '\t')) return "";
	while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i >= n || line[i] != '"') return "";
	i++;
	usz b = i;
	if (i >= n || !is_ident_start(line[i])) return "";
	while (i < n && (is_word(line[i]) || line[i] == '.' || line[i] == '/')) i++;
	if (i >= n || line[i] != '"') return "";
	String name = line[b:i - b];
	i++;
	while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i != n) return "";
	return name;
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR
fn Define match_define(String line)
{
	Define d;
	if (!line.starts_with("#define")) return d;
	usz i = 7;
	usz n = line.len;
	if (i >= n || (line[i] != ' ' && line[i] != '\t')) return d;
	while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i >= n || !is_ident_start(line[i])) return d;
	usz b = i;
	while (i < n && is_word(line[i])) i++;
	d.name = line[b:i - b];
	if (i < n && line[i] == '(')
	{
		i++;
		usz pb = i;
		while (i < n && is_param_char(line[i])) i++;
		if (i >= n || line[i] != ')') return d;
		d.params = line[pb:i - pb];
		d.has_params = true;
		i++;
	}
	if (i >= n || line[i] != ' ') return d;
	while (i < n && line[i] == ' ') i++;
	d.expr = line[i:n - i];
	d.ok = true;
	return d;
}

fn String[] parse_parameters(String params)
{
	usz count = 1;
	foreach (c : params) if (c == ',') count++;
	String[] parts = mem::talloc_array(String, (sz)count);
	usz k = 0;
	usz start = 0;
	for (usz i = 0; i <= params.len; i++)
	{
		if (i == params.len || params[i] == ',')
		{
			parts[k++] = params[start:i - start].trim();
			start = i + 1;
		}
	}
	return parts;
}

// Appends text with each whole word replaced by the macro's argument (use_params) or the constant of that name.
fn void map_words(DString* sb, String text, String[] params, String[] args, bool use_params)
{
	usz i = 0;
	usz n = text.len;
	while (i < n)
	{
		if (is_word(text[i]))
		{
			usz j = i;
			while (j < n && is_word(text[j])) j++;
			String w = text[i:j - i];
			String rep = w;
			if (use_params)
			{
				for (usz k = params.len; k > 0; k--)
				{
					if (params[k - 1] == w)
					{
						rep = args[k - 1];
						break;
					}
				}
			}
			else
			{
				foreach (c : constants)
				{
					if (c.name == w) rep = c.text;
				}
			}
			sb.append(rep);
			i = j;
		}
		else
		{
			sb.append_char(text[i]);
			i++;
		}
	}
}

fn String expand_call(String name, String param_text, String original)
{
	String[] args = parse_parameters(param_text);
	foreach (m : macros)
	{
		if (m.name == name)
		{
			if (m.params.len != args.len) return original;
			DString body = dstring::temp();
			map_words(&body, m.expr, m.params, args, true);
			DString res = dstring::temp();
			map_words(&res, body.str_view(), {}, {}, false);
			return res.str_view();
		}
	}
	return original;
}

fn void expand_literal(String text)
{
	usz n = text.len;
	usz i = 0;
	while (i < n)
	{
		if (text[i] == '#')
		{
			usz j = i + 1;
			if (j < n && is_ident_start(text[j]))
			{
				while (j < n && is_word(text[j])) j++;
				String name = text[i + 1:j - i - 1];
				if (j < n && text[j] == '(')
				{
					j++;
					usz b = j;
					while (j < n && is_param_char(text[j])) j++;
					if (j + 1 < n && text[j] == ')' && text[j + 1] == '#')
					{
						output.append(expand_call(name, text[b:j - b], text[i:j + 2 - i]));
						i = j + 2;
						continue;
					}
				}
			}
			output.append_char('#');
			i++;
		}
		else
		{
			output.append_char(text[i]);
			i++;
		}
	}
}

fn String read_text(String name)
{
	char[] data = file::load_temp(name)!!;
	return (String)data;
}

fn void preprocess(String source, int depth)
{
	String[] lines = source.tsplit("\n");
	bool ends_with_newline = source.ends_with("\n");
	usz count = lines.len;
	if (lines[count - 1].len == 0) count--;
	for (usz n = 0; n < count; n++)
	{
		String line = lines[n];
		String inc = match_include(line);
		if (inc.len > 0)
		{
			if (depth + 1 > MAX_INCLUDE_DEPTH) fail("maximum include depth reached");
			preprocess(read_text(inc), depth + 1);
			continue;
		}
		Define d = match_define(line);
		if (d.ok)
		{
			if (!d.has_params)
			{
				foreach (c : constants) if (c.name == d.name) fail("illegal constant redefinition");
				constants.push({ d.name, d.expr });
			}
			else
			{
				foreach (m : macros) if (m.name == d.name) fail("illegal macro redefinition");
				macros.push({ d.name, parse_parameters(d.params), d.expr });
			}
			continue;
		}
		expand_literal(line);
		if (n < count - 1 || ends_with_newline) output.append_char('\n');
	}
}

fn int main(String[] args)
{
	constants.tinit();
	macros.tinit();
	output = dstring::temp();
	String infile = args.len > 1 ? args[1] : "rsc/input.txt";
	preprocess(read_text(infile), 0);
	io::print(output.str_view());
	return 0;
}
