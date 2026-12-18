// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to walk the committed fixture folder rsc and print bare names. See ATTRIBUTION.md.
// Walk a directory/Non-recursively: list only the files of a single
// directory (no descent into subdirectories) whose names match a glob
// pattern.
import os

fn main() {
	root := 'rsc'
	mut found := []string{}
	for entry in os.ls(root) or { panic(err) } {
		path := os.join_path(root, entry)
		if !os.is_dir(path) && entry.match_glob('*.mp3') {
			found << entry
		}
	}
	found.sort()
	for f in found {
		println(f)
	}
}
