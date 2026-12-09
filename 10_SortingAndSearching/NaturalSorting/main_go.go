// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Adapted from the Rosetta Code Go solution (GFDL 1.3), extended to the shared test data: the RC natural sort (features 1-5) is kept; pre-transforms for features 6-9, which the RC Go code lacks, were added. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"regexp"
	"sort"
	"strconv"
	"strings"
)

// transform is applied to a string before the RC natural-sort preprocessing
type transform func(string) string

var tests = []struct {
	list []string
	pre  transform
	disp bool
}{
	{[]string{
		"ignore leading spaces: 2-2",
		" ignore leading spaces: 2-1",
		"  ignore leading spaces: 2+0",
		"   ignore leading spaces: 2+1",
	}, nil, false},
	{[]string{
		"ignore m.a.s spaces: 2-2",
		"ignore m.a.s  spaces: 2-1",
		"ignore m.a.s   spaces: 2+0",
		"ignore m.a.s    spaces: 2+1",
	}, nil, false},
	{[]string{
		"Equiv. spaces: 3-3",
		"Equiv.\rspaces: 3-2",
		"Equiv.\fspaces: 3-1",
		"Equiv.\vspaces: 3+0",
		"Equiv.\nspaces: 3+1",
		"Equiv.\tspaces: 3+2",
	}, nil, true},
	{[]string{
		"cASE INDEPENENT: 3-2",
		"caSE INDEPENENT: 3-1",
		"casE INDEPENENT: 3+0",
		"case INDEPENENT: 3+1",
	}, nil, false},
	{[]string{
		"foo100bar99baz0.txt",
		"foo100bar10baz0.txt",
		"foo1000bar99baz10.txt",
		"foo1000bar99baz9.txt",
	}, nil, false},
	{[]string{
		"The Wind in the Willows",
		"The 40th step more",
		"The 39 steps",
		"Wanda",
	}, title, false},
	{[]string{
		"Equiv. ý accents: 2-2",
		"Equiv. Ý accents: 2-1",
		"Equiv. y accents: 2+0",
		"Equiv. Y accents: 2+1",
	}, accents, false},
	{[]string{
		"Ĳ ligatured ij",
		"no ligature",
	}, ligatures, false},
	{[]string{
		"Start with an ʒ: 2-2",
		"Start with an ſ: 2-1",
		"Start with an ß: 2+0",
		"Start with an s: 2+1",
	}, replacements, false},
}

// features 6-9 (not in the RC Go code)
func title(s string) string {
	l := strings.ToLower(s)
	for _, p := range []string{"the ", "an ", "a "} {
		if strings.HasPrefix(l, p) {
			return s[len(p):]
		}
	}
	return s
}

func accents(s string) string {
	return strings.NewReplacer(
		"À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C",
		"È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I",
		"Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O",
		"Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y",
		"à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c",
		"è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i",
		"ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o",
		"ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y").Replace(s)
}

func ligatures(s string) string {
	return strings.NewReplacer("Æ", "AE", "Ĳ", "IJ", "Œ", "OE", "æ", "ae", "ĳ", "ij", "œ", "oe").Replace(s)
}

func replacements(s string) string {
	return strings.NewReplacer("ß", "ss", "ſ", "s", "ʒ", "s").Replace(s)
}

// show whitespace controls as escapes
var display = strings.NewReplacer("\t", "\\t", "\n", "\\n", "\v", "\\u000b", "\f", "\\u000c", "\r", "\\r")

func main() {
	fmt.Println("The 9 string lists, sorted 'naturally':\n")
	for i, test := range tests {
		if i > 0 {
			fmt.Println()
		}
		l := make(list, len(test.list))
		for j, s := range test.list {
			l[j] = newNatStr(s, test.pre)
		}
		sort.Sort(l)
		for _, s := range l {
			if test.disp {
				fmt.Printf("'%s'\n", display.Replace(s.s))
			} else {
				fmt.Printf("'%s'\n", s.s)
			}
		}
	}
}

// natStr associates a string with a preprocessed form
type natStr struct {
	s string // original
	t []tok  // preprocessed "sub-fields"
}

func newNatStr(s string, pre transform) (t natStr) {
	t.s = s
	if pre != nil {
		s = pre(s)
	}
	s = strings.ToLower(strings.Join(strings.Fields(s), " "))
	x := dx.FindAllString(s, -1)
	t.t = make([]tok, len(x))
	for i, s := range x {
		if n, err := strconv.Atoi(s); err == nil {
			t.t[i].n = n
		} else {
			t.t[i].s = s
		}
	}
	return t
}

var dx = regexp.MustCompile(`\d+|\D+`)

// rule is to use s unless it is empty, then use n
type tok struct {
	s string
	n int
}

// rule 2 of "numeric sub-fields" from talk page
func (f1 tok) Cmp(f2 tok) int {
	switch {
	case f1.s == "":
		switch {
		case f2.s > "" || f1.n < f2.n:
			return -1
		case f1.n > f2.n:
			return 1
		}
	case f2.s == "" || f1.s > f2.s:
		return 1
	case f1.s < f2.s:
		return -1
	}
	return 0
}

type list []natStr

func (l list) Len() int      { return len(l) }
func (l list) Swap(i, j int) { l[i], l[j] = l[j], l[i] }
func (l list) Less(i, j int) bool {
	ti := l[i].t
	for k, t := range l[j].t {
		if k == len(ti) {
			return true
		}
		switch ti[k].Cmp(t) {
		case -1:
			return true
		case 1:
			return false
		}
	}
	return false
}
