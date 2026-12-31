// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
package main

import (
	"fmt"
	"os"
	"strings"
)

const maxIncludeDepth = 5

type macro struct {
	params []string
	expr   string
}

var constants = map[string]string{}
var macros = map[string]macro{}
var out strings.Builder

func isWord(c byte) bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_'
}
func isIdentStart(c byte) bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}
func isParamChar(c byte) bool {
	return isWord(c) || c == '.' || c == ',' || c == ' ' || c == '\t'
}

func fail(message string) {
	fmt.Fprintln(os.Stderr, message)
	os.Exit(1)
}

// #include "file" -> file name, or ""
func matchInclude(line string) string {
	if !strings.HasPrefix(line, "#include") {
		return ""
	}
	i := 8
	if i >= len(line) || (line[i] != ' ' && line[i] != '\t') {
		return ""
	}
	for i < len(line) && (line[i] == ' ' || line[i] == '\t') {
		i++
	}
	if i >= len(line) || line[i] != '"' {
		return ""
	}
	i++
	b := i
	if i >= len(line) || !isIdentStart(line[i]) {
		return ""
	}
	for i < len(line) && (isWord(line[i]) || line[i] == '.' || line[i] == '/') {
		i++
	}
	if i >= len(line) || line[i] != '"' {
		return ""
	}
	name := line[b:i]
	i++
	for i < len(line) && (line[i] == ' ' || line[i] == '\t') {
		i++
	}
	if i != len(line) {
		return ""
	}
	return name
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR
func matchDefine(line string) (name string, params string, hasParams bool, expr string, ok bool) {
	if !strings.HasPrefix(line, "#define") {
		return
	}
	i, n := 7, len(line)
	if i >= n || (line[i] != ' ' && line[i] != '\t') {
		return
	}
	for i < n && (line[i] == ' ' || line[i] == '\t') {
		i++
	}
	if i >= n || !isIdentStart(line[i]) {
		return
	}
	b := i
	for i < n && isWord(line[i]) {
		i++
	}
	name = line[b:i]
	if i < n && line[i] == '(' {
		i++
		pb := i
		for i < n && isParamChar(line[i]) {
			i++
		}
		if i >= n || line[i] != ')' {
			return
		}
		params = line[pb:i]
		hasParams = true
		i++
	}
	if i >= n || line[i] != ' ' {
		return
	}
	for i < n && line[i] == ' ' {
		i++
	}
	expr = line[i:]
	ok = true
	return
}

func parseParameters(params string) []string {
	parts := strings.Split(params, ",")
	for i := range parts {
		parts[i] = strings.TrimSpace(parts[i])
	}
	return parts
}

// Replaces whole words by f(word), or keeps the word when f says no.
func mapWords(text string, f func(string) (string, bool)) string {
	var res strings.Builder
	for i := 0; i < len(text); {
		if isWord(text[i]) {
			j := i
			for j < len(text) && isWord(text[j]) {
				j++
			}
			w := text[i:j]
			if r, ok := f(w); ok {
				res.WriteString(r)
			} else {
				res.WriteString(w)
			}
			i = j
		} else {
			res.WriteByte(text[i])
			i++
		}
	}
	return res.String()
}

func expandCall(name, paramText, original string) string {
	args := parseParameters(paramText)
	m, found := macros[name]
	if !found || len(args) != len(m.params) {
		return original
	}
	body := mapWords(m.expr, func(w string) (string, bool) {
		for k := len(m.params) - 1; k >= 0; k-- {
			if m.params[k] == w {
				return args[k], true
			}
		}
		return "", false
	})
	return mapWords(body, func(w string) (string, bool) {
		c, ok := constants[w]
		return c, ok
	})
}

func expandLiteral(text string) string {
	var res strings.Builder
	n := len(text)
	for i := 0; i < n; {
		if text[i] == '#' {
			j := i + 1
			if j < n && isIdentStart(text[j]) {
				for j < n && isWord(text[j]) {
					j++
				}
				name := text[i+1 : j]
				if j < n && text[j] == '(' {
					j++
					b := j
					for j < n && isParamChar(text[j]) {
						j++
					}
					if j+1 < n && text[j] == ')' && text[j+1] == '#' {
						res.WriteString(expandCall(name, text[b:j], text[i:j+2]))
						i = j + 2
						continue
					}
				}
			}
			res.WriteByte('#')
			i++
		} else {
			res.WriteByte(text[i])
			i++
		}
	}
	return res.String()
}

func preprocess(source string, depth int) {
	lines := strings.Split(source, "\n")
	endsWithNewline := strings.HasSuffix(source, "\n")
	if lines[len(lines)-1] == "" {
		lines = lines[:len(lines)-1]
	}
	for n, line := range lines {
		if inc := matchInclude(line); inc != "" {
			if depth+1 > maxIncludeDepth {
				fail("maximum include depth reached")
			}
			data, err := os.ReadFile(inc)
			if err != nil {
				fail(err.Error())
			}
			preprocess(string(data), depth+1)
			continue
		}
		if name, params, hasParams, expr, ok := matchDefine(line); ok {
			if !hasParams {
				if _, dup := constants[name]; dup {
					fail("illegal constant redefinition '" + name + "'")
				}
				constants[name] = expr
			} else {
				if _, dup := macros[name]; dup {
					fail("illegal macro redefinition '" + name + "'")
				}
				macros[name] = macro{parseParameters(params), expr}
			}
			continue
		}
		out.WriteString(expandLiteral(line))
		if n < len(lines)-1 || endsWithNewline {
			out.WriteByte('\n')
		}
	}
}

func main() {
	infile := "rsc/input.txt"
	if len(os.Args) > 1 {
		infile = os.Args[1]
	}
	data, err := os.ReadFile(infile)
	if err != nil {
		fail(err.Error())
	}
	preprocess(string(data), 0)
	fmt.Print(out.String())
}
