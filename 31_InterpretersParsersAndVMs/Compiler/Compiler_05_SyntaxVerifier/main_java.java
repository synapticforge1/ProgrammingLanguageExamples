// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (the Rosetta Code Java solution is a token-based checker that prints a different result format, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from args[0] when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {
    static class Failed extends RuntimeException {
        Failed() { super(null, null, false, false); }
    }

    static String src = ""; // the statement being checked
    static int pos;         // current position in it

    static char ch(int i) { return i < src.length() ? src.charAt(i) : '\0'; }
    static boolean isSpace(char c) { return c == ' ' || (c >= 9 && c <= 13); }
    static boolean isDigit(char c) { return c >= '0' && c <= '9'; }
    static boolean isAlpha(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
    static boolean isAlnum(char c) { return isDigit(c) || isAlpha(c); }

    static boolean at(char c) {
        if (ch(pos) == c) { pos++; return true; }
        return false;
    }

    static boolean test(String s) {
        return src.startsWith(s, pos) && !isAlnum(ch(pos + s.length())) && ch(pos + s.length()) != '_';
    }

    static boolean is(String s) {
        if (test(s)) { pos += s.length(); return true; }
        return false;
    }

    static void error(String message) {
        System.out.print("false  " + src + "\n" + " ".repeat(pos + 7) + "^ " + message + "\n");
        throw new Failed();
    }

    static void skipSpace() { while (isSpace(ch(pos))) pos++; }

    static void expr(int level) {
        skipSpace();
        if (at('(')) {
            expr(0);
            if (!at(')')) error("missing close paren");
        } else if (level <= 4 && is("not")) {
            expr(6);
        } else if (test("or") || test("and") || test("not")) {
            error("expected a primary, found an operator");
        } else if (isDigit(ch(pos))) {
            while (isDigit(ch(pos))) pos++;
        } else if (isAlpha(ch(pos))) {
            while (isAlnum(ch(pos)) || ch(pos) == '_') pos++;
        } else {
            error("expected a primary");
        }

        while (true) { // then look for zero or more valid following operators
            skipSpace();
            if (level <= 2 && is("or")) expr(3);
            else if (level <= 3 && is("and")) expr(4);
            else if (level <= 4 && (at('=') || at('<'))) expr(5);
            else if (level == 5 && (ch(pos) == '=' || ch(pos) == '<')) error("non-associative");
            else if (level <= 6 && (at('+') || at('-'))) expr(7);
            else if (level <= 7 && (at('*') || at('/'))) expr(8);
            else break;
        }
    }

    static void parse(String source) {
        src = source;
        pos = 0;
        try {
            expr(0);
            if (pos < src.length()) error("unexpected character following valid parse");
            System.out.print(" true  " + src + "\n");
        } catch (Failed e) {
        }
    }

    public static void main(String[] args) throws Exception {
        String path = args.length > 0 ? args[0] : "rsc/input.txt";
        for (String line : Files.readString(Path.of(path)).split("\n")) {
            if (line.endsWith("\r")) line = line.substring(0, line.length() - 1);
            if (!line.isEmpty()) parse(line);
        }
        System.out.flush();
    }
}
