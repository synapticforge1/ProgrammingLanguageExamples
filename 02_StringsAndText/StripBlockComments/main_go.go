// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's Go solution strips only non-nested comments, which the shared data does not allow). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

// Strips first nest of block comments
func commentStripper1(txt, deliml, delimr string) string {
	out := ""
	if strings.Contains(txt, deliml) {
		indx := strings.Index(txt, deliml)
		out += txt[:indx]
		txt = txt[indx+len(deliml):]
		txt = commentStripper1(txt, deliml, delimr)
		if !strings.Contains(txt, delimr) {
			panic("Cannot find closing comment delimiter in " + txt)
		}
		indx = strings.Index(txt, delimr)
		out += txt[indx+len(delimr):]
	} else {
		out = txt
	}
	return out
}

// Strips nests of block comments; the delimiters default to /* and */
func newStripper(deliml, delimr string) func(string) string {
	if deliml == "" || delimr == "" {
		deliml, delimr = "/*", "*/"
	}
	return func(txt string) string {
		for strings.Contains(txt, deliml) {
			txt = commentStripper1(txt, deliml, delimr)
		}
		return txt
	}
}

func main() {
	strip := newStripper("", "")

	fmt.Println("\nNON-NESTED BLOCK COMMENT EXAMPLE:")
	sample := strings.Join([]string{
		"  /**",
		"   * Some comments",
		"   * longer comments here that we can parse.",
		"   *",
		"   * Rahoo ",
		"   */",
		"   function subroutine() {",
		"    a = /* inline comment */ b + c ;",
		"   }",
		"   /*/ <-- tricky comments */",
		"",
		"   /**",
		"    * Another comment.",
		"    */",
		"    function something() {",
		"    }",
	}, "\n")
	fmt.Println(strip(sample))

	fmt.Println("\nNESTED BLOCK COMMENT EXAMPLE:")
	sample = strings.Join([]string{
		"  /**",
		"   * Some comments",
		"   * longer comments here that we can parse.",
		"   *",
		"   * Rahoo ",
		"   *//*",
		"   function subroutine() {",
		"    a = /* inline comment */ b + c ;",
		"   }",
		"   /*/ <-- tricky comments */",
		"   */",
		"   /**",
		"    * Another comment.",
		"    */",
		"    function something() {",
		"    }",
	}, "\n")
	fmt.Println(strip(sample))
}
