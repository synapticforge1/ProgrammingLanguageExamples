// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
	print('\x1b[?1049h\x1b[H\n')
	print('Alternate buffer!\n')
	for i := 5; i > 0; i-- {
		print('Going back in: ${i}\n')
	}
	print('\x1b[?1049l\n')
}
