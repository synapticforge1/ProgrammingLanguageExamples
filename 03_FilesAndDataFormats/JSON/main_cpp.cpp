// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Written for this collection from main_py.py (the Rosetta Code C++ solutions need the U++ or nlohmann/json library, which is not available, so a small parser and writer are hand-made). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cctype>
#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>

// One value type for every JSON value: an object keeps its keys and values in parallel vectors (order kept).
struct Json {
    enum Type { Null, Bool, Int, Real, String, Array, Object } type = Null;
    long long i = 0;
    double d = 0;
    std::string s;
    std::vector<std::string> keys;
    std::vector<Json> items;

    static Json integer(long long v) { Json j; j.type = Int; j.i = v; return j; }
    static Json string(std::string v) { Json j; j.type = String; j.s = std::move(v); return j; }
    static Json array() { Json j; j.type = Array; return j; }
    static Json object() { Json j; j.type = Object; return j; }
    Json &add(Json v) { items.push_back(std::move(v)); return *this; }
    Json &add(const std::string &key, Json v) { keys.push_back(key); items.push_back(std::move(v)); return *this; }
    const Json &get(const std::string &key) const {
        for (size_t k = 0; k < keys.size(); k++)
            if (keys[k] == key) return items[k];
        throw "no such key";
    }
};

struct Parser {
    const std::string &s;
    size_t pos = 0;

    void ws() { while (pos < s.size() && std::isspace((unsigned char)s[pos])) pos++; }

    std::string parse_string() {
        std::string out;
        pos++; // opening quote
        while (s[pos] != '"') {
            char c = s[pos++];
            if (c == '\\') {
                c = s[pos++];
                switch (c) {
                    case 'n': c = '\n'; break;
                    case 't': c = '\t'; break;
                    case 'r': c = '\r'; break;
                    case 'b': c = '\b'; break;
                    case 'f': c = '\f'; break;
                    default: break;
                }
            }
            out += c;
        }
        pos++; // closing quote
        return out;
    }

    Json parse_value() {
        ws();
        if (s[pos] == '{') {
            Json obj = Json::object();
            pos++;
            ws();
            if (s[pos] == '}') { pos++; return obj; }
            for (;;) {
                ws();
                std::string key = parse_string();
                ws();
                pos++; // ':'
                obj.add(key, parse_value());
                ws();
                if (s[pos++] == '}') return obj;
            }
        } else if (s[pos] == '[') {
            Json arr = Json::array();
            pos++;
            ws();
            if (s[pos] == ']') { pos++; return arr; }
            for (;;) {
                arr.add(parse_value());
                ws();
                if (s[pos++] == ']') return arr;
            }
        } else if (s[pos] == '"') {
            return Json::string(parse_string());
        } else if (s.compare(pos, 4, "true") == 0) {
            pos += 4;
            Json b; b.type = Json::Bool; b.i = 1;
            return b;
        } else if (s.compare(pos, 5, "false") == 0) {
            pos += 5;
            Json b; b.type = Json::Bool;
            return b;
        } else if (s.compare(pos, 4, "null") == 0) {
            pos += 4;
            return Json();
        }
        size_t len = s.find_first_not_of("+-0123456789.eE", pos);
        std::string t = s.substr(pos, len == std::string::npos ? len : len - pos);
        pos += t.size();
        if (t.find_first_of(".eE") != std::string::npos) {
            Json r; r.type = Json::Real; r.d = std::strtod(t.c_str(), nullptr);
            return r;
        }
        return Json::integer(std::strtoll(t.c_str(), nullptr, 10));
    }
};

Json parse_json(const std::string &text) {
    Parser parser{text};
    return parser.parse_value();
}

std::string quote(const std::string &s) {
    std::string out = "\"";
    for (char c : s) {
        switch (c) {
            case '"': out += "\\\""; break;
            case '\\': out += "\\\\"; break;
            case '\n': out += "\\n"; break;
            case '\t': out += "\\t"; break;
            case '\r': out += "\\r"; break;
            default: out += c;
        }
    }
    return out + "\"";
}

std::string to_json(const Json &j) {
    switch (j.type) {
        case Json::Null: return "null";
        case Json::Bool: return j.i ? "true" : "false";
        case Json::Int: return std::to_string(j.i);
        case Json::Real: return std::to_string(j.d);
        case Json::String: return quote(j.s);
        case Json::Array: {
            std::string out = "[";
            for (size_t k = 0; k < j.items.size(); k++) out += (k ? "," : "") + to_json(j.items[k]);
            return out + "]";
        }
        case Json::Object: {
            std::string out = "{";
            for (size_t k = 0; k < j.items.size(); k++) out += (k ? "," : "") + quote(j.keys[k]) + ":" + to_json(j.items[k]);
            return out + "}";
        }
    }
    return "";
}

int main() {
    // Build a new data structure and serialize it.
    Json sample = Json::object();
    sample.add("blue", Json::array().add(Json::integer(1)).add(Json::integer(2)));
    sample.add("ocean", Json::string("water"));
    std::cout << to_json(sample) << "\n";

    // Load a JSON string into the data structure.
    Json data = parse_json(R"({ "foo": 1, "bar": [10, "apples"] })");
    std::cout << "foo = " << data.get("foo").i << "\n";
    std::cout << "bar = " << to_json(data.get("bar")) << "\n";
    return 0;
}
