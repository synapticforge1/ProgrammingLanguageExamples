// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data (the markers are a parameter; trim_space for the task's trimming rule). See ATTRIBUTION.md.
fn main() {
	s := 'apples ; pears # and bananas'
	println(strip_comment(s, ';#'))
	println(strip_comment(s, '!'))
}

fn strip_comment(source string, comment_chars string) string {
	if source.index_any(comment_chars) >= 0 {
		return source.substr(0, source.index_any(comment_chars)).trim_space()
	}
	return source.trim_space()
}
