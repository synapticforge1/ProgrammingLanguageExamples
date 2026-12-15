// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn String wrap(String text, int line_width)
{
	String[] words = text.tsplit(" ");
	DString wrapped;
	wrapped.tinit();
	wrapped.append(words[0]);
	int space_left = line_width - (int)words[0].len;
	foreach (word : words[1..])
	{
		int len = (int)word.len;
		if (len + 1 > space_left)
		{
			wrapped.append("\n");
			wrapped.append(word);
			space_left = line_width - len;
		}
		else
		{
			wrapped.append(" ");
			wrapped.append(word);
			space_left -= 1 + len;
		}
	}
	return wrapped.str_view();
}

fn void main()
{
	String txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour.";
	io::printn(wrap(txt, 75));
	io::printn("");
	io::printn(wrap(txt, 45));
	io::printn("");
	io::printn(wrap(txt, 85));
}
