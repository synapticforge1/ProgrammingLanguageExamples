// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Transliterated from main_rs.rs (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module string_case;
import std::io;

fn char up(char c)
{
	return (c >= 'a' && c <= 'z') ? c - 32 : c;
}

fn char low(char c)
{
	return (c >= 'A' && c <= 'Z') ? c + 32 : c;
}

fn bool is_alpha(char c)
{
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
}

fn String upper(String s)
{
	char[] out = mem::new_array(char, s.len);
	foreach (i, c : s) out[i] = up(c);
	return (String)out;
}

fn String lower(String s)
{
	char[] out = mem::new_array(char, s.len);
	foreach (i, c : s) out[i] = low(c);
	return (String)out;
}

fn String swapcase(String s)
{
	char[] out = mem::new_array(char, s.len);
	foreach (i, c : s) out[i] = (c >= 'A' && c <= 'Z') ? low(c) : up(c);
	return (String)out;
}

fn String capitalize(String s)
{
	char[] out = mem::new_array(char, s.len);
	foreach (i, c : s) out[i] = i == 0 ? up(c) : low(c);
	return (String)out;
}

// like Python's str.title(): a letter after a non-letter starts a word
fn String title(String s)
{
	char[] out = mem::new_array(char, s.len);
	bool prev_alpha = false;
	foreach (i, c : s)
	{
		bool a = is_alpha(c);
		out[i] = a ? (prev_alpha ? low(c) : up(c)) : c;
		prev_alpha = a;
	}
	return (String)out;
}

// like Python's string.capwords(): capitalize each space-separated word
fn String capwords(String s)
{
	char[] out = mem::new_array(char, s.len);
	bool start = true;
	foreach (i, c : s)
	{
		if (c == ' ')
		{
			out[i] = c;
			start = true;
		}
		else
		{
			out[i] = start ? up(c) : low(c);
			start = false;
		}
	}
	return (String)out;
}

fn void main()
{
	String s = "alphaBETA";
	io::printn(upper(s));
	io::printn(lower(s));
	io::printn(swapcase(s));
	io::printn(capitalize("fOo bAR"));
	io::printn(title("fOo bAR"));
	io::printn(capwords("fOo bAR"));
	io::printn(title("foo's bar"));
	io::printn(capwords("foo's bar"));
}
