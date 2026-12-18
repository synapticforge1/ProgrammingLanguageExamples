// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to walk the committed fixture tree rsc/music instead of building one. See ATTRIBUTION.md.
// Walk a directory/Recursively: walk a small directory tree recursively and
// print the files whose names match a glob pattern. Results are collected
// and sorted for stable output.
import os

fn walk(dir string, pattern string, mut found []string) {
	for entry in os.ls(dir) or { panic(err) } {
		path := dir + '/' + entry
		if os.is_dir(path) {
			walk(path, pattern, mut found)
		} else if entry.match_glob(pattern) {
			found << path
		}
	}
}

fn main() {
	root := 'rsc/music'
	mut found := []string{}
	walk(root, '*.mp3', mut found)
	found.sort()
	for f in found {
		println(f[root.len + 1..])
	}
}
