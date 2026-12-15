// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (words are split on single spaces, so the double space after a period is kept, as in Python's textwrap). See ATTRIBUTION.md.
fn wrap(text string, line_width int) string {
	words := text.split(' ')
	mut wrapped := words[0]
	mut space_left := line_width - wrapped.len
	for word in words[1..] {
		if word.len + 1 > space_left {
			wrapped += '\n' + word
			space_left = line_width - word.len
		} else {
			wrapped += ' ' + word
			space_left -= 1 + word.len
		}
	}
	return wrapped
}

const txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour."

fn main() {
	println(wrap(txt, 75))
	println('')
	println(wrap(txt, 45))
	println('')
	println(wrap(txt, 85))
}
