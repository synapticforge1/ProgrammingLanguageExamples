// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

fn main() {
	raw_text := os.read_file('rsc/Traceback.txt')!.replace('\r\n', '\n')
	for p in raw_text.split('\n\n') {
		if p.contains('SystemError') {
			index := p.index('Traceback (most recent call last):') or { -1 }
			if index != -1 {
				println(p[index..])
				println('----------------')
			}
		}
	}
}
