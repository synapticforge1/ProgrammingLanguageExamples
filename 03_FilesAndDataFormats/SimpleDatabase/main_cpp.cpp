// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code's C++ solution uses other commands and a different record format, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_cpp/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
#include <algorithm>
#include <chrono>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>
#include <print>
#include <sstream>
#include <string>
#include <thread>
#include <utility>
#include <vector>

namespace fs = std::filesystem;
using Row = std::vector<std::string>;

struct Args {
    std::string command = "pa", desc, tag, date;
    std::vector<std::pair<std::string, std::string>> fields;
    bool interactive = false;
};

static const std::string WORK = "work_cpp", DB = "work_cpp/simdb.csv";

// ---- CSV (quotes, doubled quotes, commas) ----
static std::vector<Row> parse_csv(const std::string &s) {
    std::vector<Row> rows;
    Row row;
    std::string f;
    bool inq = false, any = false;
    for (size_t i = 0; i < s.size(); i++) {
        char c = s[i];
        if (inq) {
            if (c == '"') {
                if (i + 1 < s.size() && s[i + 1] == '"') { f += '"'; i++; } else inq = false;
            } else f += c;
        } else if (c == '"') { inq = any = true; }
        else if (c == ',') { row.push_back(f); f.clear(); any = true; }
        else if (c == '\n' || c == '\r') {
            if (c == '\r' && i + 1 < s.size() && s[i + 1] == '\n') i++;
            if (any || !f.empty()) { row.push_back(f); rows.push_back(row); }
            row.clear(); f.clear(); any = false;
        } else { f += c; any = true; }
    }
    if (any || !f.empty()) { row.push_back(f); rows.push_back(row); }
    return rows;
}

static std::string csv_line(const Row &row) {
    std::string out;
    for (size_t i = 0; i < row.size(); i++) {
        if (i) out += ',';
        if (row[i].find_first_of(",\"\r\n") != std::string::npos) {
            out += '"';
            for (char c : row[i]) { if (c == '"') out += '"'; out += c; }
            out += '"';
        } else out += row[i];
    }
    return out + "\n";
}

static std::string slurp(const std::string &p) {
    std::ifstream in(p, std::ios::binary);
    return std::string(std::istreambuf_iterator<char>(in), {});
}
static void spit(const std::string &p, const std::string &t, bool app = false) {
    std::ofstream out(p, std::ios::binary | (app ? std::ios::app : std::ios::trunc));
    out << t;
}
static bool exists_db() { std::error_code ec; return fs::exists(DB, ec); }
static std::vector<Row> read_rows() { return parse_csv(slurp(DB)); }
static std::string fld(const Row &r, size_t i) { return i < r.size() ? r[i] : ""; }

static void print_record(const Row &r) {
    std::print("\nDate: {}\nTag: {}\nDesc: {}\nFields: {}\n", fld(r, 3), fld(r, 1), fld(r, 0), fld(r, 2));
}

// ---- commands ----
static void do_add(const Args &a) {
    // a Python dict: a repeated key keeps its first place and takes the last value
    std::vector<std::pair<std::string, std::string>> d;
    for (auto &kv : a.fields) {
        auto it = std::find_if(d.begin(), d.end(), [&](auto &e) { return e.first == kv.first; });
        if (it != d.end()) it->second = kv.second; else d.push_back(kv);
    }
    std::string fields = "{";
    for (size_t i = 0; i < d.size(); i++) {
        if (i) fields += ", ";
        fields += "'" + d[i].first + "': '" + d[i].second + "'";
    }
    fields += "}";
    spit(DB, csv_line({a.desc, a.tag, fields, a.date}), true);
    std::println("Added record to simdb.csv");
}

static void do_remove(const Args &a) {
    if (a.desc.empty()) { std::println("Error: -d (description) is required to identify the record to remove."); return; }
    if (!exists_db()) { std::println("Database not found."); return; }
    std::string out;
    for (auto &r : read_rows()) if (r[0] != a.desc) out += csv_line(r);
    spit(DB, out);
    std::println("Removed records matching \"{}\"", a.desc);
}

static void do_pl() {
    if (!exists_db()) { std::println("Database empty or not found."); return; }
    auto rows = read_rows();
    if (!rows.empty()) print_record(rows.back()); else std::println("No records found.");
}

static void do_pt(const Args &a) {
    if (a.tag.empty()) { std::println("Error: -t (tag) is required for this command."); return; }
    if (!exists_db()) { std::println("Database not found."); return; }
    for (auto &r : read_rows()) if (r.size() > 1 && r[1] == a.tag) print_record(r);
}

static void do_pa() {
    if (!exists_db()) { std::println("Database not found."); return; }
    std::vector<Row> recs;
    for (auto &r : read_rows()) if (r.size() >= 4) recs.push_back(r);
    if (recs.empty()) { std::println("No records to display."); return; }
    std::stable_sort(recs.begin(), recs.end(), [](const Row &x, const Row &y) { return x[3] < y[3]; });
    for (auto &r : recs) print_record(r);
}

// returns false when the session should end
static bool run_logic(Args &a) {
    if (a.command == "exit") { std::println("Exiting..."); return false; }
    if (a.command == "add") {
        if (a.date.empty()) {
            std::time_t t = std::time(nullptr);
            char buf[64];
            std::strftime(buf, sizeof buf, "%Y-%m-%dT%H:%M:%S.000000+00:00", std::gmtime(&t));
            a.date = buf;
        }
        do_add(a);
    } else if (a.command == "remove") do_remove(a);
    else if (a.command == "pl") do_pl();
    else if (a.command == "pt") do_pt(a);
    else if (a.command == "pa") do_pa();
    return true;
}

static bool parse_args(const std::vector<std::string> &t, Args &a) {
    bool have = false;
    for (size_t i = 0; i < t.size(); i++) {
        const std::string &s = t[i];
        if (s == "-d" || s == "--description") { if (i + 1 >= t.size()) return false; a.desc = t[++i]; }
        else if (s == "-t" || s == "--tag") { if (i + 1 >= t.size()) return false; a.tag = t[++i]; }
        else if (s == "-D" || s == "--date") { if (i + 1 >= t.size()) return false; a.date = t[++i]; }
        else if (s == "-f" || s == "--field") {
            if (i + 2 >= t.size()) return false;
            a.fields.push_back({t[i + 1], t[i + 2]});
            i += 2;
        } else if (s == "-i" || s == "--interactive") a.interactive = true;
        else if (s == "add" || s == "remove" || s == "pl" || s == "pt" || s == "pa" || s == "exit") {
            if (have) return false;
            a.command = s; have = true;
        } else return false;
    }
    return true;
}

// shlex.split: whitespace, 'single' and "double" quotes
static std::vector<std::string> shlex(const std::string &s) {
    std::vector<std::string> out;
    std::string cur;
    bool in = false;
    char q = 0;
    for (char c : s) {
        if (q) { if (c == q) q = 0; else cur += c; }
        else if (c == '\'' || c == '"') { q = c; in = true; }
        else if (c == ' ' || c == '\t') { if (in) { out.push_back(cur); cur.clear(); in = false; } }
        else { cur += c; in = true; }
    }
    if (in) out.push_back(cur);
    return out;
}

static void start_interactive() {
    std::println("--- SimDB Interactive Mode (Type 'exit' to quit) ---");
    std::string line;
    for (;;) {
        std::print("\nsimdb> ");
        std::fflush(stdout);
        if (!std::getline(std::cin, line)) break;
        size_t b = line.find_first_not_of(" \t\r\n"), e = line.find_last_not_of(" \t\r\n");
        if (b == std::string::npos) continue;
        Args a;
        if (!parse_args(shlex(line.substr(b, e - b + 1)), a)) { std::cerr << "simdb: invalid arguments\n"; continue; }
        if (!run_logic(a)) break;
    }
}

static void remove_work() {
    for (int i = 0; i < 50; i++) {
        std::error_code ec;
        fs::remove_all(WORK, ec);
        std::error_code ec2;
        bool there = fs::exists(WORK, ec2) || ec2;
        if (!there) return;
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
    std::error_code ec;
    fs::remove_all(WORK, ec);
    if (ec) { std::cerr << "cannot remove " << WORK << "\n"; std::exit(1); }
}

int main(int argc, char **argv) {
    remove_work();
    fs::create_directories(WORK);
    spit(DB, slurp("rsc/simdb.csv"));
    Args a;
    if (parse_args(std::vector<std::string>(argv + 1, argv + argc), a)) {
        if (a.interactive) start_interactive(); else run_logic(a);
    }
    remove_work();
    return 0;
}
