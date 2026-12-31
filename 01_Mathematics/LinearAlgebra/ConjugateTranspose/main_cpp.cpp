// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output of main_py.py. See ATTRIBUTION.md.
// Changed from the Rosetta Code code: the three matrices are main_py.py's; matrices compare equal within 1e-14 per part, as main_py.py
// does; the printing is main_py.py's "%g%+gj" with the fields right-aligned.
#include <algorithm>
#include <cassert>
#include <cmath>
#include <complex>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

template <typename scalar_type> class complex_matrix {
public:
    using element_type = std::complex<scalar_type>;

    complex_matrix(size_t rows, size_t columns)
        : rows_(rows), columns_(columns), elements_(rows * columns) {}

    complex_matrix(size_t rows, size_t columns, element_type value)
        : rows_(rows), columns_(columns), elements_(rows * columns, value) {}

    complex_matrix(size_t rows, size_t columns,
        const std::initializer_list<std::initializer_list<element_type>>& values)
        : rows_(rows), columns_(columns), elements_(rows * columns) {
        assert(values.size() <= rows_);
        size_t i = 0;
        for (const auto& row : values) {
            assert(row.size() <= columns_);
            std::copy(begin(row), end(row), &elements_[i]);
            i += columns_;
        }
    }

    size_t rows() const { return rows_; }
    size_t columns() const { return columns_; }

    const element_type& operator()(size_t row, size_t column) const {
        assert(row < rows_);
        assert(column < columns_);
        return elements_[row * columns_ + column];
    }
    element_type& operator()(size_t row, size_t column) {
        assert(row < rows_);
        assert(column < columns_);
        return elements_[row * columns_ + column];
    }

    // equal within 1e-14 in each part (main_py.py's isequal)
    friend bool operator==(const complex_matrix& a, const complex_matrix& b) {
        if (a.rows_ != b.rows_ || a.columns_ != b.columns_)
            return false;
        for (size_t i = 0; i < a.elements_.size(); ++i) {
            if (!(std::abs(a.elements_[i].real() - b.elements_[i].real()) < 1e-14 &&
                  std::abs(a.elements_[i].imag() - b.elements_[i].imag()) < 1e-14))
                return false;
        }
        return true;
    }

private:
    size_t rows_;
    size_t columns_;
    std::vector<element_type> elements_;
};

template <typename scalar_type>
complex_matrix<scalar_type> product(const complex_matrix<scalar_type>& a,
                                    const complex_matrix<scalar_type>& b) {
    assert(a.columns() == b.rows());
    size_t arows = a.rows();
    size_t bcolumns = b.columns();
    size_t n = a.columns();
    complex_matrix<scalar_type> c(arows, bcolumns);
    for (size_t i = 0; i < arows; ++i) {
        for (size_t j = 0; j < n; ++j) {
            for (size_t k = 0; k < bcolumns; ++k)
                c(i, k) += a(i, j) * b(j, k);
        }
    }
    return c;
}

template <typename scalar_type>
complex_matrix<scalar_type>
conjugate_transpose(const complex_matrix<scalar_type>& a) {
    size_t rows = a.rows(), columns = a.columns();
    complex_matrix<scalar_type> b(columns, rows);
    for (size_t i = 0; i < columns; i++) {
        for (size_t j = 0; j < rows; j++) {
            b(i, j) = std::conj(a(j, i));
        }
    }
    return b;
}

template <typename scalar_type>
std::string to_string(const std::complex<scalar_type>& c) {
    char buf[64];
    std::snprintf(buf, sizeof buf, "%g%+gj", c.real(), c.imag());
    return buf;
}

template <typename scalar_type>
void print(std::ostream& out, const complex_matrix<scalar_type>& a) {
    size_t rows = a.rows(), columns = a.columns();
    size_t width = 0;
    for (size_t row = 0; row < rows; ++row)
        for (size_t column = 0; column < columns; ++column)
            width = std::max(width, to_string(a(row, column)).size());
    for (size_t row = 0; row < rows; ++row) {
        for (size_t column = 0; column < columns; ++column) {
            if (column > 0)
                out << ", ";
            std::string s = to_string(a(row, column));
            out << std::string(width - s.size(), ' ') << s;
        }
        out << '\n';
    }
}

template <typename scalar_type>
bool is_hermitian_matrix(const complex_matrix<scalar_type>& matrix) {
    if (matrix.rows() != matrix.columns())
        return false;
    return matrix == conjugate_transpose(matrix);
}

template <typename scalar_type>
bool is_normal_matrix(const complex_matrix<scalar_type>& matrix) {
    if (matrix.rows() != matrix.columns())
        return false;
    auto c = conjugate_transpose(matrix);
    return product(c, matrix) == product(matrix, c);
}

template <typename scalar_type>
bool is_identity_matrix(const complex_matrix<scalar_type>& matrix) {
    if (matrix.rows() != matrix.columns())
        return false;
    size_t rows = matrix.rows();
    complex_matrix<scalar_type> identity(rows, rows);
    for (size_t i = 0; i < rows; ++i)
        identity(i, i) = 1;
    return matrix == identity;
}

template <typename scalar_type>
bool is_unitary_matrix(const complex_matrix<scalar_type>& matrix) {
    if (matrix.rows() != matrix.columns())
        return false;
    auto c = conjugate_transpose(matrix);
    auto p = product(c, matrix);
    return is_identity_matrix(p) && p == product(matrix, c);
}

template <typename scalar_type>
void test(const complex_matrix<scalar_type>& matrix) {
    std::cout << "\nMatrix:\n";
    print(std::cout, matrix);
    std::cout << "Its conjugate transpose:\n";
    print(std::cout, conjugate_transpose(matrix));
    auto yn = [](bool b) { return b ? "True" : "False"; };
    std::cout << "Hermitian? " << yn(is_hermitian_matrix(matrix)) << ".\n";
    std::cout << "Normal?    " << yn(is_normal_matrix(matrix)) << ".\n";
    std::cout << "Unitary?   " << yn(is_unitary_matrix(matrix)) << ".\n";
}

int main() {
    using matrix = complex_matrix<double>;

    matrix matrix1(2, 2, {{{3, 0}, {2, 1}},
                          {{2, -1}, {1, 0}}});

    matrix matrix2(3, 3, {{{1, 0}, {1, 0}, {0, 0}},
                          {{0, 0}, {1, 0}, {1, 0}},
                          {{1, 0}, {0, 0}, {1, 0}}});

    double n = std::sqrt(2.0) / 2.0;
    matrix matrix3(3, 3, {{{n, 0}, {n, 0}, {0, 0}},
                          {{0, -n}, {0, n}, {0, 0}},
                          {{0, 0}, {0, 0}, {0, 1}}});

    test(matrix1);
    test(matrix2);
    test(matrix3);
    return 0;
}
