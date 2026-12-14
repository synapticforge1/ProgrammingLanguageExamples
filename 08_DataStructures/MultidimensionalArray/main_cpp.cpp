// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code C++ solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <array>
#include <print>
#include <string>
#include <vector>

// A 2-D array kept in one flat vector; `fortran` selects column-major (order='F') storage.
struct Matrix {
    std::vector<int> data;
    int rows, cols;
    bool fortran;

    int index_of(int i, int j) const { return fortran ? j * rows + i : i * cols + j; }
    int get(int i, int j) const { return data[index_of(i, j)]; }
};

static std::string format_vec(const std::vector<int>& v) {
    std::string s = "[";
    for (size_t k = 0; k < v.size(); k++) {
        if (k > 0) s += ' ';
        s += std::to_string(v[k]);
    }
    return s + "]";
}

static void print_matrix(const std::string& name, const Matrix& m) {
    std::println("{}:", name);
    for (int i = 0; i < m.rows; i++) {
        std::vector<int> row;
        for (int j = 0; j < m.cols; j++) row.push_back(m.get(i, j));
        std::println("{}{}{}", i == 0 ? "[" : " ", format_vec(row), i == m.rows - 1 ? "]" : "");
    }
    std::println("");
}

// a.reshape(-1): row by row (C order)
static std::vector<int> reshape(const Matrix& m) {
    std::vector<int> out;
    for (int i = 0; i < m.rows; i++)
        for (int j = 0; j < m.cols; j++) out.push_back(m.get(i, j));
    return out;
}

// a.reshape(-1, order='F'): column by column
static std::vector<int> reshape_order_f(const Matrix& m) {
    std::vector<int> out;
    for (int j = 0; j < m.cols; j++)
        for (int i = 0; i < m.rows; i++) out.push_back(m.get(i, j));
    return out;
}

int main() {
    Matrix a{{1, 2, 3, 4}, 2, 2, false};  // stored 1 2 3 4, row-major
    Matrix b{{1, 3, 2, 4}, 2, 2, true};   // same values, stored column-major

    print_matrix("a", a);
    print_matrix("b", b);
    std::println("reshaped a:\n{}\n", format_vec(reshape(a)));
    std::println("reshaped b:\n{}\n", format_vec(reshape(b)));
    std::println("reshaped b order a:\n{}", format_vec(reshape_order_f(b)));
    return 0;
}
