// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's V solution strips only non-nested comments, which the shared data does not allow). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Strips first nest of block comments
fn commentstripper1(txt0 string, deliml string, delimr string) string {
	mut txt := txt0
	mut out := ''
	if txt.contains(deliml) {
		mut indx := txt.index(deliml) or { 0 }
		out += txt[..indx]
		txt = txt[indx + deliml.len..]
		txt = commentstripper1(txt, deliml, delimr)
		assert txt.contains(delimr), 'Cannot find closing comment delimiter in $txt'
		indx = txt.index(delimr) or { 0 }
		out += txt[indx + delimr.len..]
	} else {
		out = txt
	}
	return out
}

// Strips nests of block comments
fn commentstripper(txt0 string, deliml string, delimr string) string {
	mut txt := txt0
	for txt.contains(deliml) {
		txt = commentstripper1(txt, deliml, delimr)
	}
	return txt
}

fn main() {
	println('\nNON-NESTED BLOCK COMMENT EXAMPLE:')
	mut sample := [
		'  /**',
		'   * Some comments',
		'   * longer comments here that we can parse.',
		'   *',
		'   * Rahoo ',
		'   */',
		'   function subroutine() {',
		'    a = /* inline comment */ b + c ;',
		'   }',
		'   /*/ <-- tricky comments */',
		'',
		'   /**',
		'    * Another comment.',
		'    */',
		'    function something() {',
		'    }',
	].join('\n')
	println(commentstripper(sample, '/*', '*/'))

	println('\nNESTED BLOCK COMMENT EXAMPLE:')
	sample = [
		'  /**',
		'   * Some comments',
		'   * longer comments here that we can parse.',
		'   *',
		'   * Rahoo ',
		'   *//*',
		'   function subroutine() {',
		'    a = /* inline comment */ b + c ;',
		'   }',
		'   /*/ <-- tricky comments */',
		'   */',
		'   /**',
		'    * Another comment.',
		'    */',
		'    function something() {',
		'    }',
	].join('\n')
	println(commentstripper(sample, '/*', '*/'))
}
