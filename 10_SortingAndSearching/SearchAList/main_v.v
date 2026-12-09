// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const (
	haystacks = ['Zig', 'Zag', 'Wally', 'Ronald', 'Bush', 'Krusty', 'Charlie', 'Bush', 'Bozo']
	needles   = ['Washington', 'Bush']
)

fn main() {
	for nee in needles {
		mut found := -1
		for idx, hay in haystacks {
			if nee == hay {
				found = idx
				break
			}
		}
		if found == -1 {
			println('${nee} is not in haystack')
		} else {
			println('${found} ${nee}')
		}
	}
}
