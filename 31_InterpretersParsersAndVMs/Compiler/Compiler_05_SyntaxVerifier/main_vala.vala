// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; bool results replace C's longjmp.
string src;      // the statement being checked
int pos = 0;     // current position in it

char ch (int i) {
    return i < src.length ? (char) src[i] : '\0';
}

bool is_space (char c) { return c == ' ' || (c >= 9 && c <= 13); }
bool is_digit (char c) { return c >= '0' && c <= '9'; }
bool is_alpha (char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
bool is_alnum (char c) { return is_digit (c) || is_alpha (c); }

bool at (char c) {
    if (ch (pos) == c) { pos++; return true; }
    return false;
}

bool test (string s) {
    int n = s.length;
    return pos + n <= src.length && src.substring (pos, n) == s
        && !is_alnum (ch (pos + n)) && ch (pos + n) != '_';
}

bool is_word (string s) {
    if (test (s)) { pos += s.length; return true; }
    return false;
}

// fail prints the error report and returns false so the callers can stop.
bool fail (string message) {
    print ("false  %s\n%s^ %s\n", src, string.nfill (pos + 7, ' '), message);
    return false;
}

void skip_space () {
    while (is_space (ch (pos))) pos++;
}

bool expr (int level) {
    skip_space ();
    if (at ('(')) {
        if (!expr (0)) return false;
        if (!at (')')) return fail ("missing close paren");
    } else if (level <= 4 && is_word ("not")) {
        if (!expr (6)) return false;
    } else if (test ("or") || test ("and") || test ("not")) {
        return fail ("expected a primary, found an operator");
    } else if (is_digit (ch (pos))) {
        while (is_digit (ch (pos))) pos++;
    } else if (is_alpha (ch (pos))) {
        while (is_alnum (ch (pos)) || ch (pos) == '_') pos++;
    } else {
        return fail ("expected a primary");
    }

    while (true) { // then look for zero or more valid following operators
        skip_space ();
        if (level <= 2 && is_word ("or")) {
            if (!expr (3)) return false;
        } else if (level <= 3 && is_word ("and")) {
            if (!expr (4)) return false;
        } else if (level <= 4 && (at ('=') || at ('<'))) {
            if (!expr (5)) return false;
        } else if (level == 5 && (ch (pos) == '=' || ch (pos) == '<')) {
            return fail ("non-associative");
        } else if (level <= 6 && (at ('+') || at ('-'))) {
            if (!expr (7)) return false;
        } else if (level <= 7 && (at ('*') || at ('/'))) {
            if (!expr (8)) return false;
        } else {
            break;
        }
    }
    return true;
}

void parse (string source) {
    src = source;
    pos = 0;
    if (!expr (0)) return;
    if (pos < src.length) {
        fail ("unexpected character following valid parse");
        return;
    }
    print (" true  %s\n", src);
}

void main (string[] args) {
    string path = args.length > 1 ? args[1] : "rsc/input.txt";
    string text;
    try {
        FileUtils.get_contents (path, out text);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
        Process.exit (1);
    }
    foreach (string raw in text.split ("\n")) {
        string line = raw.has_suffix ("\r") ? raw.substring (0, raw.length - 1) : raw;
        if (line.length > 0) parse (line);
    }
}
