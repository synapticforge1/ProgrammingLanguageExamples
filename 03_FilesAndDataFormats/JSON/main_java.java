// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Written for this collection from main_py.py (the Rosetta Code Java solution needs the Gson library, which is not available, so a small parser and writer are hand-made). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class Main {
    // A JSON object is a LinkedHashMap, an array an ArrayList, numbers are Long or Double.
    static String s;
    static int pos;

    static void ws() {
        while (pos < s.length() && Character.isWhitespace(s.charAt(pos))) pos++;
    }

    static String parseString() {
        StringBuilder sb = new StringBuilder();
        pos++; // opening quote
        while (s.charAt(pos) != '"') {
            char c = s.charAt(pos++);
            if (c == '\\') {
                c = s.charAt(pos++);
                switch (c) {
                    case 'n': sb.append('\n'); break;
                    case 't': sb.append('\t'); break;
                    case 'r': sb.append('\r'); break;
                    case 'b': sb.append('\b'); break;
                    case 'f': sb.append('\f'); break;
                    case 'u': sb.append((char) Integer.parseInt(s.substring(pos, pos + 4), 16)); pos += 4; break;
                    default: sb.append(c);
                }
            } else {
                sb.append(c);
            }
        }
        pos++; // closing quote
        return sb.toString();
    }

    static Object parseValue() {
        ws();
        char c = s.charAt(pos);
        if (c == '{') {
            Map<String, Object> obj = new LinkedHashMap<>();
            pos++;
            ws();
            if (s.charAt(pos) == '}') { pos++; return obj; }
            while (true) {
                ws();
                String key = parseString();
                ws();
                pos++; // ':'
                obj.put(key, parseValue());
                ws();
                if (s.charAt(pos++) == '}') return obj;
            }
        } else if (c == '[') {
            List<Object> arr = new ArrayList<>();
            pos++;
            ws();
            if (s.charAt(pos) == ']') { pos++; return arr; }
            while (true) {
                arr.add(parseValue());
                ws();
                if (s.charAt(pos++) == ']') return arr;
            }
        } else if (c == '"') {
            return parseString();
        } else if (s.startsWith("true", pos)) {
            pos += 4;
            return Boolean.TRUE;
        } else if (s.startsWith("false", pos)) {
            pos += 5;
            return Boolean.FALSE;
        } else if (s.startsWith("null", pos)) {
            pos += 4;
            return null;
        }
        int start = pos;
        while (pos < s.length() && "+-0123456789.eE".indexOf(s.charAt(pos)) >= 0) pos++;
        String t = s.substring(start, pos);
        if (t.matches("[-+]?\\d+")) return Long.parseLong(t);
        return Double.parseDouble(t);
    }

    static Object parse(String text) {
        s = text;
        pos = 0;
        return parseValue();
    }

    static String toJson(Object x) {
        if (x == null) return "null";
        if (x instanceof String) {
            return "\"" + ((String) x).replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n")
                .replace("\t", "\\t").replace("\r", "\\r") + "\"";
        }
        if (x instanceof Map) {
            StringBuilder sb = new StringBuilder("{");
            boolean first = true;
            for (Map.Entry<?, ?> e : ((Map<?, ?>) x).entrySet()) {
                if (!first) sb.append(',');
                first = false;
                sb.append(toJson(e.getKey())).append(':').append(toJson(e.getValue()));
            }
            return sb.append('}').toString();
        }
        if (x instanceof List) {
            StringBuilder sb = new StringBuilder("[");
            boolean first = true;
            for (Object v : (List<?>) x) {
                if (!first) sb.append(',');
                first = false;
                sb.append(toJson(v));
            }
            return sb.append(']').toString();
        }
        return x.toString();
    }

    public static void main(String[] args) {
        Map<String, Object> sample = new LinkedHashMap<>();
        sample.put("blue", List.of(1, 2));
        sample.put("ocean", "water");
        System.out.println(toJson(sample));

        @SuppressWarnings("unchecked")
        Map<String, Object> data = (Map<String, Object>) parse("{ \"foo\": 1, \"bar\": [10, \"apples\"] }");
        System.out.println("foo = " + data.get("foo"));
        System.out.println("bar = " + toJson(data.get("bar")));
    }
}
