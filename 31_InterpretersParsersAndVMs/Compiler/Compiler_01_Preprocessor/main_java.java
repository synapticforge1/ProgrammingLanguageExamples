// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    static final int MAX_INCLUDE_DEPTH = 5;
    static final Map<String, String> constants = new HashMap<>();
    static final Map<String, String[]> macroParams = new HashMap<>();
    static final Map<String, String> macroExpr = new HashMap<>();
    static final StringBuilder out = new StringBuilder();

    static boolean isWord(char c) { return Character.isLetterOrDigit(c) && c < 128 || c == '_'; }
    static boolean isIdentStart(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'; }
    static boolean isParamChar(char c) { return isWord(c) || c == '.' || c == ',' || c == ' ' || c == '\t'; }

    static void fail(String message) {
        System.err.println(message);
        System.exit(1);
    }

    // #include "file" -> file name, or null
    static String matchInclude(String line) {
        if (!line.startsWith("#include")) return null;
        int i = 8;
        if (i >= line.length() || (line.charAt(i) != ' ' && line.charAt(i) != '\t')) return null;
        while (i < line.length() && (line.charAt(i) == ' ' || line.charAt(i) == '\t')) i++;
        if (i >= line.length() || line.charAt(i) != '"') return null;
        int b = ++i;
        if (i >= line.length() || !isIdentStart(line.charAt(i))) return null;
        while (i < line.length() && (isWord(line.charAt(i)) || line.charAt(i) == '.' || line.charAt(i) == '/')) i++;
        if (i >= line.length() || line.charAt(i) != '"') return null;
        String name = line.substring(b, i);
        i++;
        while (i < line.length() && (line.charAt(i) == ' ' || line.charAt(i) == '\t')) i++;
        return i == line.length() ? name : null;
    }

    // #define NAME EXPR or #define NAME(PARAMS) EXPR -> {name, params or null, expr}, or null
    static String[] matchDefine(String line) {
        if (!line.startsWith("#define")) return null;
        int i = 7, n = line.length();
        if (i >= n || (line.charAt(i) != ' ' && line.charAt(i) != '\t')) return null;
        while (i < n && (line.charAt(i) == ' ' || line.charAt(i) == '\t')) i++;
        if (i >= n || !isIdentStart(line.charAt(i))) return null;
        int b = i;
        while (i < n && isWord(line.charAt(i))) i++;
        String name = line.substring(b, i);
        String params = null;
        if (i < n && line.charAt(i) == '(') {
            int pb = ++i;
            while (i < n && isParamChar(line.charAt(i))) i++;
            if (i >= n || line.charAt(i) != ')') return null;
            params = line.substring(pb, i);
            i++;
        }
        if (i >= n || line.charAt(i) != ' ') return null;
        while (i < n && line.charAt(i) == ' ') i++;
        return new String[] { name, params, line.substring(i) };
    }

    static String[] parseParameters(String params) {
        String[] parts = params.split(",", -1);
        for (int i = 0; i < parts.length; i++) parts[i] = parts[i].strip();
        return parts;
    }

    static int indexOf(String[] a, String w) {
        for (int i = a.length - 1; i >= 0; i--) if (a[i].equals(w)) return i;
        return -1;
    }

    static String expandCall(String name, String paramText, String original) {
        String[] args = parseParameters(paramText);
        String[] params = macroParams.get(name);
        if (params == null || args.length != params.length) return original;
        StringBuilder body = new StringBuilder();
        String expr = macroExpr.get(name);
        for (int i = 0; i < expr.length(); ) {
            if (isWord(expr.charAt(i))) {
                int j = i;
                while (j < expr.length() && isWord(expr.charAt(j))) j++;
                String w = expr.substring(i, j);
                int k = indexOf(params, w);
                body.append(k >= 0 ? args[k] : w);
                i = j;
            } else {
                body.append(expr.charAt(i++));
            }
        }
        StringBuilder res = new StringBuilder();
        String text = body.toString();
        for (int i = 0; i < text.length(); ) {
            if (isWord(text.charAt(i))) {
                int j = i;
                while (j < text.length() && isWord(text.charAt(j))) j++;
                String w = text.substring(i, j);
                res.append(constants.getOrDefault(w, w));
                i = j;
            } else {
                res.append(text.charAt(i++));
            }
        }
        return res.toString();
    }

    static String expandLiteral(String text) {
        StringBuilder res = new StringBuilder();
        int n = text.length();
        for (int i = 0; i < n; ) {
            if (text.charAt(i) == '#') {
                int j = i + 1;
                if (j < n && isIdentStart(text.charAt(j))) {
                    while (j < n && isWord(text.charAt(j))) j++;
                    String name = text.substring(i + 1, j);
                    if (j < n && text.charAt(j) == '(') {
                        int b = ++j;
                        while (j < n && isParamChar(text.charAt(j))) j++;
                        if (j + 1 < n && text.charAt(j) == ')' && text.charAt(j + 1) == '#') {
                            res.append(expandCall(name, text.substring(b, j), text.substring(i, j + 2)));
                            i = j + 2;
                            continue;
                        }
                    }
                }
                res.append('#');
                i++;
            } else {
                res.append(text.charAt(i++));
            }
        }
        return res.toString();
    }

    static void preprocess(String source, int depth) throws IOException {
        List<String> lines = new ArrayList<>(List.of(source.split("\n", -1)));
        boolean endsWithNewline = source.endsWith("\n");
        if (lines.get(lines.size() - 1).isEmpty()) lines.remove(lines.size() - 1);
        for (int n = 0; n < lines.size(); n++) {
            String line = lines.get(n);
            String inc = matchInclude(line);
            if (inc != null) {
                if (depth + 1 > MAX_INCLUDE_DEPTH) fail("maximum include depth reached");
                preprocess(Files.readString(Paths.get(inc)), depth + 1);
                continue;
            }
            String[] def = matchDefine(line);
            if (def != null) {
                if (def[1] == null) {
                    if (constants.containsKey(def[0])) fail("illegal constant redefinition '" + def[0] + "'");
                    constants.put(def[0], def[2]);
                } else {
                    if (macroParams.containsKey(def[0])) fail("illegal macro redefinition '" + def[0] + "'");
                    macroParams.put(def[0], parseParameters(def[1]));
                    macroExpr.put(def[0], def[2]);
                }
                continue;
            }
            out.append(expandLiteral(line));
            if (n < lines.size() - 1 || endsWithNewline) out.append('\n');
        }
    }

    public static void main(String[] args) throws IOException {
        String infile = args.length > 0 ? args[0] : "rsc/input.txt";
        preprocess(Files.readString(Paths.get(infile)), 0);
        System.out.print(out);
        System.out.flush();
    }
}
