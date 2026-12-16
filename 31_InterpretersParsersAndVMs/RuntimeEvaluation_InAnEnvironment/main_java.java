// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (the Rosetta Code Java solution compiles a class through javax.tools and writes a class file; not used here). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Java has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
import java.util.Map;

public class Main {
    static class Parser {
        private final String s;
        private final Map<String, Long> env;
        private int pos = 0;

        Parser(String s, Map<String, Long> env) {
            this.s = s;
            this.env = env;
        }

        long run() {
            long v = parsePower();
            skip();
            if (pos != s.length()) throw new IllegalStateException("trailing input");
            return v;
        }

        private void skip() {
            while (pos < s.length() && s.charAt(pos) == ' ') pos++;
        }

        private long parseAtom() {
            skip();
            if (pos < s.length() && Character.isDigit(s.charAt(pos))) {
                long v = 0;
                while (pos < s.length() && Character.isDigit(s.charAt(pos))) v = v * 10 + (s.charAt(pos++) - '0');
                return v;
            }
            if (pos < s.length() && (Character.isLetter(s.charAt(pos)) || s.charAt(pos) == '_')) {
                int start = pos;
                while (pos < s.length() && (Character.isLetterOrDigit(s.charAt(pos)) || s.charAt(pos) == '_')) pos++;
                Long v = env.get(s.substring(start, pos));
                if (v == null) throw new IllegalStateException("unbound name");
                return v;
            }
            if (pos < s.length() && s.charAt(pos) == '(') {
                pos++;
                long v = parsePower();
                skip();
                if (pos >= s.length() || s.charAt(pos) != ')') throw new IllegalStateException("expected )");
                pos++;
                return v;
            }
            throw new IllegalStateException("syntax error");
        }

        // power := atom [ "**" power ]   (right associative)
        private long parsePower() {
            long base = parseAtom();
            skip();
            if (s.startsWith("**", pos)) {
                pos += 2;
                long e = parsePower();
                long r = 1;
                for (long i = 0; i < e; i++) r *= base;
                return r;
            }
            return base;
        }
    }

    static long evalIn(String code, Map<String, Long> env) {
        return new Parser(code, env).run();
    }

    static long evalWithX(String code, long a, long b) {
        return evalIn(code, Map.of("x", b)) - evalIn(code, Map.of("x", a));
    }

    public static void main(String[] args) {
        System.out.println(evalWithX("2 ** x", 3, 5));
    }
}
