// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads os.Args[1] or rsc/input.txt.
package main

import (
	"fmt"
	"os"
	"regexp"
)

func main() {
	infile := "rsc/input.txt"
	if len(os.Args) > 1 {
		infile = os.Args[1]
	}
	data, err := os.ReadFile(infile)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	re := regexp.MustCompile(`(\s)include\("([^"]+)"\)(\s)`)
	output := re.ReplaceAllStringFunc(string(data), func(s string) string {
		m := re.FindStringSubmatch(s)
		content, err := os.ReadFile(m[2])
		if err != nil {
			fmt.Fprintln(os.Stderr, "Warning:", err)
			return s
		}
		return m[1] + string(content) + m[3]
	})
	fmt.Print(output)
}
